const express = require("express");
const { FieldValue } = require("firebase-admin/firestore");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");
const { HttpError } = require("../utils/http-error");
const { dayKey, isDayKey, tournamentStatus } = require("../utils/dates");
const { planCourtBooking } = require("../utils/booking-rules");
const {
  isExpired,
  release,
  expireOne,
  expireStale,
} = require("../utils/booking-hold");
const { notifyBookingStatus } = require("../services/push"); // PUSH

const router = express.Router();
const bookings = db.collection("bookings");
const locks = db.collection("slotLocks");
const venuesCol = db.collection("venues");
const tournamentsCol = db.collection("tournaments");

const STATUS_LABEL = {
  pending: "Chờ duyệt",
  approved: "Đã duyệt",
  cancelled: "Đã hủy",
};

const newCode = () => `SN${1000000 + Math.floor(Math.random() * 9000000)}`;

/** Mã đơn chưa ai dùng (đối soát sao kê tìm đơn theo mã nên không được trùng). Gọi trong transaction. */
async function uniqueCode(tx) {
  for (let i = 0; i < 5; i++) {
    const code = newCode();
    const snap = await tx.get(bookings.where("code", "==", code).limit(1));
    if (snap.empty) return code;
  }
  throw new HttpError(503, "Hệ thống đang bận, vui lòng thử lại.");
}
const lockId = (venueId, court, key, hour) =>
  `${venueId}_${court}_${key}_${hour}`;
const showDay = (key) => key.split("-").reverse().join("/");
const pad = (n) => String(n).padStart(2, "0");

/** Timestamp Firestore -> chuỗi ISO (không có thì null). */
const iso = (t) => (t && t.toDate ? t.toDate().toISOString() : null);

/** Đổi document thành JSON gọn để trả cho app. */
function toJson(doc) {
  const d = doc.data();
  return {
    id: doc.id,
    ...d,
    statusLabel: STATUS_LABEL[d.status],
    createdAt: iso(d.createdAt),
    paidAt: iso(d.paidAt), decidedAt: iso(d.decidedAt),
    claimedAt: iso(d.claimedAt),
  };
}
const newestFirst = (a, b) =>
  (b.createdAt || "").localeCompare(a.createdAt || "");

async function getVenue(id) {
  if (typeof id !== "string" || !id) throw new HttpError(400, "Thiếu venueId.");
  const doc = await venuesCol.doc(id).get();
  if (!doc.exists) throw new HttpError(404, "Không tìm thấy sân.");
  return { id: doc.id, ...doc.data() };
}

function checkPay(pay) {
  if (!["ck", "tt"].includes(pay)) {
    throw new HttpError(
      400,
      "pay phải là ck (chuyển khoản) hoặc tt (trực tiếp).",
    );
  }
}

function needProfile(user) {
  if (!user.hasProfile) {
    throw new HttpError(
      400,
      "Hãy hoàn tất hồ sơ (họ tên, số điện thoại) trước khi đặt.",
    );
  }
}

/** Phần chung của mọi đơn. */
function baseBooking(user, pay, total) {
  return {
    code: newCode(),
    userId: user.uid,
    userName: user.name,
    userPhone: user.phone,
    status: "pending",
    cancelType: null,
    pay,
    paymentStatus: "unpaid",
    total,
    createdAt: FieldValue.serverTimestamp(),
  };
}

// ================= KHÁCH =================

// GET /bookings/taken?venueId=v909&date=2026-11-03
router.get("/taken", async (req, res, next) => {
  try {
    const { venueId, date } = req.query;
    if (typeof venueId !== "string" || !venueId || !isDayKey(date)) {
      throw new HttpError(400, "Cần venueId và date dạng YYYY-MM-DD.");
    }
    await expireStale();
    const snap = await locks
      .where("venueId", "==", venueId)
      .where("date", "==", date)
      .get();
    res.json(
      snap.docs.map((d) => ({ court: d.get("court"), hour: d.get("hour") })),
    );
  } catch (e) {
    next(e);
  }
});

// POST /bookings/quote: tính trước tiền, không lưu gì
router.post("/quote", async (req, res, next) => {
  try {
    const venue = await getVenue(req.body.venueId);
    const plan = planCourtBooking(venue, req.body);
    res.json({
      total: plan.total,
      sessions: plan.days.length,
      start: plan.start,
      end: plan.end,
    });
  } catch (e) {
    next(e);
  }
});

// POST /bookings/court: đặt sân
router.post("/court", requireUser, async (req, res, next) => {
  try {
    needProfile(req.user);
    checkPay(req.body.pay);
    const venue = await getVenue(req.body.venueId);
    const plan = planCourtBooking(venue, req.body);

    const cells = plan.days.flatMap((d) =>
      plan.hours.map((h) => ({ key: dayKey(d), hour: h })),
    );
    const lockIds = cells.map((c) =>
      lockId(venue.id, plan.court, c.key, c.hour),
    );
    const ref = bookings.doc();
    await expireStale(); // nhả các khung giờ quá hạn trước khi kiểm tra trùng
    const data = {
      ...baseBooking(req.user, req.body.pay, plan.total),
      type: "court",
      venueId: venue.id,
      venueName: venue.name,
      court: plan.court,
      mode: plan.mode,
      start: plan.start,
      end: plan.end,
      wds: plan.weekdays,
      slots: plan.hours,
      sessions: plan.days.length,
      lockIds,
    };

    await db.runTransaction(async (tx) => {
      // Kiểm tra lại sân ngay trong transaction (phòng admin vừa tạm ngưng)
      const vSnap = await tx.get(venuesCol.doc(venue.id));
      if (!vSnap.exists || vSnap.get("accepting") === false) {
        throw new HttpError(400, "Sân đang tạm ngưng nhận khách.");
      }
      // Đọc toàn bộ phiếu giữ chỗ trước, thấy phiếu nào đã có là dừng
      const snaps = await tx.getAll(...lockIds.map((id) => locks.doc(id)));
      const hit = snaps.findIndex((s) => s.exists);
      if (hit >= 0) {
        const c = cells[hit];
        throw new HttpError(
          409,
          `Sân ${plan.court} ngày ${showDay(c.key)} lúc ${pad(c.hour)}:00 đã có người đặt.`,
        );
      }
      const code = await uniqueCode(tx);
      // Tạo đơn và toàn bộ phiếu giữ chỗ cùng lúc
      tx.create(ref, { ...data, code });
      cells.forEach((c, i) => {
        tx.create(locks.doc(lockIds[i]), {
          venueId: venue.id,
          court: plan.court,
          date: c.key,
          hour: c.hour,
          bookingId: ref.id,
          userId: req.user.uid,
        });
      });
    });

    res.status(201).json(toJson(await ref.get()));
  } catch (e) {
    next(e);
  }
});

// POST /bookings/tournament: đăng ký giải
router.post("/tournament", requireUser, async (req, res, next) => {
  try {
    needProfile(req.user);
    checkPay(req.body.pay);
    const { tournamentId } = req.body;
    if (typeof tournamentId !== "string" || !tournamentId) {
      throw new HttpError(400, "Thiếu tournamentId.");
    }
    const tRef = tournamentsCol.doc(tournamentId);
    const ref = bookings.doc();
    await expireStale(); // trả các suất quá hạn trước khi kiểm tra hết suất

    await db.runTransaction(async (tx) => {
      const snap = await tx.get(tRef);
      if (!snap.exists) throw new HttpError(404, "Không tìm thấy giải.");
      const t = snap.data();
      const status = tournamentStatus(t);
      const reason = {
        closed: "Giải đã đóng đăng ký.",
        full: "Giải đã hết suất.",
        past: "Giải đã diễn ra.",
      };
      if (status !== "open") throw new HttpError(409, reason[status]);

      // Mỗi tài khoản chỉ có một đơn còn hiệu lực cho một giải
      const mine = await tx.get(
        bookings
          .where("userId", "==", req.user.uid)
          .where("tournamentId", "==", tournamentId),
      );
      if (mine.docs.some((d) => d.get("status") !== "cancelled")) {
        throw new HttpError(409, "Bạn đã đăng ký giải này rồi.");
      }
      const code = await uniqueCode(tx);

      tx.update(tRef, { left: FieldValue.increment(-1) });
      tx.create(ref, {
        ...baseBooking(req.user, req.body.pay, Number(t.fee) || 0),
        code,
        type: "tournament",
        tournamentId,
        tournamentName: t.name,
        lockIds: [],
      });
    });

    res.status(201).json(toJson(await ref.get()));
  } catch (e) {
    next(e);
  }
});

// GET /bookings/mine: hoạt động của tôi
router.get("/mine", requireUser, async (req, res, next) => {
  try {
    await expireStale();
    const snap = await bookings.where("userId", "==", req.user.uid).get();
    res.json(snap.docs.map(toJson).sort(newestFirst));
  } catch (e) {
    next(e);
  }
});

// ================= ADMIN =================

// GET /bookings?status=pending&type=court
router.get("/", requireUser, requireAdmin, async (req, res, next) => {
  try {
    await expireStale();
    const snap = await bookings.orderBy("createdAt", "desc").get();
    // Đơn tự hủy vì quá hạn chỉ là khách bỏ ngang, admin không cần thấy
    let list = snap.docs.map(toJson).filter((b) => b.cancelType !== "expired");
    if (req.query.status)
      list = list.filter((b) => b.status === req.query.status);
    if (req.query.type) list = list.filter((b) => b.type === req.query.type);
    res.json(list);
  } catch (e) {
    next(e);
  }
});

// GET /bookings/:id: chủ đơn hoặc admin
router.get("/:id", requireUser, async (req, res, next) => {
  try {
    const ref = bookings.doc(req.params.id);
    let doc = await ref.get();
    if (!doc.exists) throw new HttpError(404, "Không tìm thấy đơn.");
    if (doc.get("userId") !== req.user.uid && req.user.role !== "admin") {
      throw new HttpError(403, "Bạn không xem được đơn này.");
    }
    // Màn QR hỏi đơn này liên tục: chỉ kiểm tra hạn của đúng đơn này
    if (isExpired(doc.data())) {
      await expireOne(ref);
      doc = await ref.get();
    }
    res.json(toJson(doc));
  } catch (e) {
    next(e);
  }
});

/**
 * Đổi trạng thái đơn trong một transaction. action: approve | reject | cancel
 * PUSH: trả về { userId, code } của đơn để báo khách sau khi lưu xong.
 */
function transition(id, action) {
  const ref = bookings.doc(id);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw new HttpError(404, "Không tìm thấy đơn.");
    const b = snap.data();

    if (action === "approve") {
      if (b.status !== "pending")
        throw new HttpError(409, "Chỉ duyệt được đơn đang chờ.");
      tx.update(ref, { status: "approved", decidedAt: FieldValue.serverTimestamp() });
      return { userId: b.userId, code: b.code }; // PUSH
    }

    const need = action === "reject" ? "pending" : "approved";
    if (b.status !== need) {
      throw new HttpError(
        409,
        action === "reject"
          ? "Chỉ từ chối được đơn đang chờ."
          : "Chỉ hủy được đơn đã duyệt.",
      );
    }
    release(tx, ref, b, action === "reject" ? "rejected" : "cancelled");
    return { userId: b.userId, code: b.code }; // PUSH
  });
}

// PATCH /bookings/:id/claim-paid: khách bấm "Tôi đã thanh toán".
// Đơn được giữ chỗ tiếp (không tự hủy) cho tới khi admin đối soát sao kê.
router.patch("/:id/claim-paid", requireUser, async (req, res, next) => {
  try {
    const ref = bookings.doc(req.params.id);
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (!snap.exists) throw new HttpError(404, "Không tìm thấy đơn.");
      const b = snap.data();
      if (b.userId !== req.user.uid) {
        throw new HttpError(403, "Bạn không sửa được đơn này.");
      }
      if (b.status === "cancelled") {
        throw new HttpError(409, "Đơn đã hết hạn giữ chỗ hoặc đã bị hủy.");
      }
      if (b.status !== "pending" || b.claimedAt) return;
      tx.update(ref, { claimedAt: FieldValue.serverTimestamp() });
    });
    res.json(toJson(await ref.get()));
  } catch (e) {
    next(e);
  }
});

// PATCH /bookings/:id/paid: admin tự đánh dấu đã nhận đủ tiền (đơn chuyển khoản).
// Nhận tiền rồi mới duyệt: đơn đang chờ thì chuyển luôn sang Đã duyệt.
router.patch("/:id/paid", requireUser, requireAdmin, async (req, res, next) => {
  try {
    const ref = bookings.doc(req.params.id);
    let pushInfo = null; // PUSH
    await db.runTransaction(async (tx) => {
      pushInfo = null; // PUSH: transaction có thể chạy lại
      const snap = await tx.get(ref);
      if (!snap.exists) throw new HttpError(404, "Không tìm thấy đơn.");
      const b = snap.data();
      if (b.pay !== "ck") {
        throw new HttpError(409, "Đơn thanh toán trực tiếp không cần đánh dấu tiền.");
      }
      if (b.status === "cancelled") {
        throw new HttpError(409, "Đơn đã hủy, không đánh dấu nhận tiền được.");
      }
      if (b.paymentStatus === "received") {
        throw new HttpError(409, "Đơn đã được ghi nhận nhận tiền.");
      }
      tx.update(ref, {
        paymentStatus: "received",
        paidAmount: b.total,
        paidAt: FieldValue.serverTimestamp(),
        ...(b.status === "pending" ? { status: "approved", decidedAt: FieldValue.serverTimestamp() } : {}),
      });
      // PUSH: đơn đang chờ thì báo "đã duyệt", đã duyệt rồi thì báo "đã nhận tiền"
      pushInfo = {
        userId: b.userId,
        code: b.code,
        status: b.status === "pending" ? "approved" : "paid",
      };
    });
    // PUSH: gửi sau khi đã lưu xong
    if (pushInfo) {
      await notifyBookingStatus(pushInfo.userId, pushInfo.code, pushInfo.status, ref.id);
    }
    res.json(toJson(await ref.get()));
  } catch (e) {
    next(e);
  }
});

// PUSH: thao tác của admin -> trạng thái báo cho khách
const PUSH_STATUS = { approve: "approved", reject: "rejected", cancel: "cancelled" };

for (const action of ["approve", "reject", "cancel"]) {
  router.patch(
    `/:id/${action}`,
    requireUser,
    requireAdmin,
    async (req, res, next) => {
      try {
        const info = await transition(req.params.id, action);
        // PUSH: gửi sau khi đã lưu xong
        await notifyBookingStatus(info.userId, info.code, PUSH_STATUS[action], req.params.id);
        res.json(toJson(await bookings.doc(req.params.id).get()));
      } catch (e) {
        next(e);
      }
    },
  );
}

module.exports = router;