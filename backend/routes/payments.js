const crypto = require("crypto");
const express = require("express");
const multer = require("multer");
const ExcelJS = require("exceljs");
const { FieldValue } = require("firebase-admin/firestore");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");
const { HttpError } = require("../utils/http-error");
const { readStatement } = require("../utils/statement");
const { notifyBookingStatus } = require("../services/push"); // PUSH

const router = express.Router();
const bookings = db.collection("bookings");

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 4 * 1024 * 1024 }, // tối đa 4MB (giới hạn của Vercel)
});

/** Nhận file ở trường "file", lỗi thì báo tiếng Việt. */
function receiveFile(req, res, next) {
  upload.single("file")(req, res, (err) => {
    if (err) {
      console.error("Lỗi multer:", err.code, err.message); // ← thêm dòng này
      return next(
        new HttpError(
          400,
          err.code === "LIMIT_FILE_SIZE"
            ? "File quá lớn (tối đa 4MB)."
            : "Không đọc được file tải lên.",
        ),
      );
    }
    next();
  });
}

const RESULT_LABEL = {
  matched: "Khớp, đã nhận tiền và duyệt đơn",
  mismatch: "Lệch số tiền",
  wrong_date: "Sai ngày chuyển khoản",
  no_date: "Không đọc được ngày giao dịch",
  not_found: "Không có đơn này",
  no_code: "Không có mã đơn, bỏ qua",
  not_transfer: "Đơn chọn thanh toán trực tiếp",
  cancelled: "Đơn đã hủy, cần liên hệ khách",
  duplicate: "Đơn đã nhận tiền trước đó",
};

/** Đọc sheet đầu tiên của file .xlsx thành mảng 2 chiều. */
async function loadGrid(buffer) {
  const wb = new ExcelJS.Workbook();
  try {
    await wb.xlsx.load(buffer);
  } catch (e) {
    throw new HttpError(400, "File không phải Excel .xlsx hợp lệ.");
  }
  const ws = wb.worksheets[0];
  if (!ws) throw new HttpError(400, "File Excel không có sheet nào.");
  const raw = ws.getSheetValues(); // raw[dòng][cột], bắt đầu từ 1
  const grid = [];
  for (let r = 1; r < raw.length; r++) {
    grid.push(Array.isArray(raw[r]) ? raw[r].slice(1) : []);
  }
  return grid;
}

/** Tìm các đơn theo mã (Firestore cho tối đa 30 giá trị mỗi lần "in"). */
async function findBookingsByCode(codes) {
  const map = new Map();
  for (let i = 0; i < codes.length; i += 30) {
    const snap = await bookings
      .where("code", "in", codes.slice(i, i + 30))
      .get();
    snap.docs.forEach((d) =>
      map.set(d.get("code"), { ref: d.ref, id: d.id, data: d.data() }),
    );
  }
  return map;
}

/** Ngày tạo đơn theo giờ Việt Nam (UTC+7), dạng 'YYYY-MM-DD'. */
function bookingDay(b) {
  const t = b.createdAt && b.createdAt.toDate ? b.createdAt.toDate() : null;
  return t ? new Date(t.getTime() + 7 * 3600 * 1000).toISOString().slice(0, 10) : null;
}

/**
 * PUSH: trạng thái báo cho khách sau khi ghi tiền vào đơn.
 * Khớp + đơn đang chờ -> "approved" (vừa tự duyệt); khớp + đã duyệt -> "paid"; lệch -> "mismatch".
 */
function paymentPushStatus(result, wasStatus) {
  if (result === "mismatch") return "mismatch";
  if (result === "matched") return wasStatus === "pending" ? "approved" : "paid";
  return null;
}

/** Ghi một dòng sao kê vào đơn. Trả về kết quả cuối (theo trạng thái đơn lúc ghi). */
function applyPayment({ ref, row }) {
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return "not_found";
    const b = snap.data();
    if (b.pay !== "ck") return "not_transfer";
    if (b.status === "cancelled") return "cancelled";
    if (b.paymentStatus === "received") return "duplicate";

    const matched = row.amount === b.total;
    tx.update(ref, {
      paymentStatus: matched ? "received" : "mismatch",
      paidAmount: row.amount,
      paymentRef: row.ref || null,
      paymentNote: row.content,
      paidAt: FieldValue.serverTimestamp(),
      // Khớp đúng tiền thì tự duyệt đơn đang chờ; lệch tiền vẫn duyệt tay
      ...(matched && b.status === "pending"
        ? { status: "approved", decidedAt: FieldValue.serverTimestamp() }
        : {}),
    });
    return matched ? "matched" : "mismatch";
  });
}

// POST /payments/import  (admin, multipart/form-data, trường "file" là file .xlsx)
router.post(
  "/import",
  requireUser,
  requireAdmin,
  receiveFile,
  async (req, res, next) => {
    try {
      if (!req.file)
        throw new HttpError(
          400,
          'Hãy chọn file Excel (.xlsx) ở trường "file".',
        );
      if (!/\.xlsx$/i.test(req.file.originalname || "")) {
        throw new HttpError(400, "Chỉ nhận file .xlsx.");
      }

      const rows = readStatement(await loadGrid(req.file.buffer));
      if (!rows) {
        throw new HttpError(
          400,
          'Không tìm thấy cột "Số tiền" và "Nội dung" trong file.',
        );
      }

      const codes = [...new Set(rows.map((r) => r.code).filter(Boolean))];
      const found = await findBookingsByCode(codes);

      const seen = new Set(); // mã đã xử lý trong file này
      const updates = []; // { index, ref, row, booking } các dòng cần ghi vào đơn
      const results = rows.map((r, index) => {
        const b = r.code ? found.get(r.code) : null;
        let result;
        if (!r.code) result = "no_code";
        else if (!b) result = "not_found";
        else if (b.data.pay !== "ck") result = "not_transfer";
        else if (b.data.status === "cancelled") result = "cancelled";
        else if (seen.has(r.code) || b.data.paymentStatus === "received")
          result = "duplicate";
        // Ngày chuyển khoản phải đúng ngày tạo đơn, không đọc được ngày thì không ghi
        else if (!r.day) result = "no_date";
        else if (r.day !== bookingDay(b.data)) result = "wrong_date";
        else if (r.amount === b.data.total) result = "matched";
        else result = "mismatch";

        if (result === "matched" || result === "mismatch") {
          seen.add(r.code); // chỉ dòng đã ghi vào đơn mới chặn dòng trùng mã phía sau
          updates.push({ index, ref: b.ref, row: r, booking: b.data }); // PUSH: giữ thông tin đơn để báo khách
        }

        return {
          row: r.row,
          time: r.time,
          amount: r.amount,
          content: r.content,
          ref: r.ref,
          code: r.code,
          bookingId: b ? b.id : null,
          expected: b ? b.data.total : null,
          customer: b ? b.data.userName : null,
          result,
          resultLabel: RESULT_LABEL[result],
        };
      });

      // Ghi vào từng đơn trong transaction riêng: đọc lại đơn ngay lúc ghi,
      // phòng admin vừa hủy / từ chối đơn trong lúc đang đối soát.
      const finals = await Promise.all(updates.map(applyPayment));
      updates.forEach((u, i) => {
        results[u.index].result = finals[i];
        results[u.index].resultLabel = RESULT_LABEL[finals[i]];
      });

      // PUSH: báo cho khách các đơn vừa được ghi tiền (gửi sau khi đã lưu xong)
      await Promise.all(
        updates.map((u, i) => {
          const status = paymentPushStatus(finals[i], u.booking.status);
          return status
            ? notifyBookingStatus(u.booking.userId, u.booking.code, status, u.ref.id)
            : null;
        }),
      );

      const summary = { total: results.length };
      for (const key of Object.keys(RESULT_LABEL)) {
        summary[key] = results.filter((x) => x.result === key).length;
      }

      // Lưu lịch sử đối soát
      await db.collection("paymentImports").add({
        fileName: req.file.originalname,
        by: req.user.uid,
        createdAt: FieldValue.serverTimestamp(),
        summary,
      });

      res.json({ summary, rows: results });
    } catch (e) {
      next(e);
    }
  },
);

// ================= SEPAY =================

const sepayEvents = db.collection("sepayTransactions");

/** So sánh chuỗi bí mật với thời gian cố định (không dò được key qua độ trễ). */
function sameSecret(a, b) {
  const x = Buffer.from(a);
  const y = Buffer.from(b);
  return x.length === y.length && crypto.timingSafeEqual(x, y);
}

/** Mã đơn SN + 7 số: lấy từ "code" SePay đã tách, không có thì tìm trong nội dung. */
function sepayCode(t) {
  for (const s of [t.code, t.content]) {
    const m = typeof s === "string" ? s.toUpperCase().match(/SN\d{7}/) : null;
    if (m) return m[0];
  }
  return null;
}

// POST /payments/sepay-webhook: SePay gọi khi tài khoản có tiền vào.
// Xác thực bằng header "Authorization: Apikey <SEPAY_API_KEY>".
// Đã nhận thì luôn trả {"success": true} (kể cả giao dịch bỏ qua) để SePay không gửi lại.
router.post("/sepay-webhook", async (req, res, next) => {
  try {
    const key = process.env.SEPAY_API_KEY;
    if (!key || !sameSecret(req.get("authorization") || "", `Apikey ${key}`)) {
      throw new HttpError(401, "Sai API key.");
    }
    const t = req.body;
    if (!Number.isInteger(t.id) || !Number.isInteger(t.transferAmount)) {
      throw new HttpError(400, "Dữ liệu webhook không hợp lệ.");
    }
    const code = sepayCode(t);
    let pushInfo = null; // PUSH

    const result = await db.runTransaction(async (tx) => {
      pushInfo = null; // PUSH: transaction có thể chạy lại
      // SePay gửi lại cùng giao dịch (lỗi mạng, gửi tay): id giữ nguyên -> bỏ qua
      const evRef = sepayEvents.doc(String(t.id));
      if ((await tx.get(evRef)).exists) return "replayed";

      let b = null;
      if (t.transferType === "in" && code) {
        const snap = await tx.get(bookings.where("code", "==", code).limit(1));
        if (!snap.empty) b = { ref: snap.docs[0].ref, data: snap.docs[0].data() };
      }

      // Cùng quy tắc với đối soát sao kê ở trên
      let result;
      if (t.transferType !== "in") result = "not_in";
      else if (!code) result = "no_code";
      else if (!b) result = "not_found";
      else if (b.data.pay !== "ck") result = "not_transfer";
      else if (b.data.status === "cancelled") result = "cancelled";
      else if (b.data.paymentStatus === "received") result = "duplicate";
      else if (t.transferAmount === b.data.total) result = "matched";
      else result = "mismatch";

      if (result === "matched" || result === "mismatch") {
        tx.update(b.ref, {
          paymentStatus: result === "matched" ? "received" : "mismatch",
          paidAmount: t.transferAmount,
          paymentRef: t.referenceCode || String(t.id),
          paymentNote: t.content || "",
          paidAt: FieldValue.serverTimestamp(),
          // Khớp đúng tiền thì tự duyệt đơn đang chờ; lệch tiền vẫn duyệt tay
          ...(result === "matched" && b.data.status === "pending"
            ? { status: "approved", decidedAt: FieldValue.serverTimestamp() }
            : {}),
        });
        // PUSH: ghi lại để báo khách sau khi lưu xong
        pushInfo = {
          userId: b.data.userId,
          code: b.data.code,
          status: paymentPushStatus(result, b.data.status),
          bookingId: b.ref.id,
        };
      }

      // Lưu lịch sử để admin tra lại và để chống xử lý trùng
      tx.create(evRef, {
        code,
        amount: t.transferAmount,
        content: t.content || "", // không có mã thì admin đọc nội dung để đoán khách
        gateway: t.gateway || "",
        ref: t.referenceCode || "",
        transactionDate: t.transactionDate || "",
        bookingId: b ? b.ref.id : null,
        result,
        createdAt: FieldValue.serverTimestamp(),
      });
      return result;
    });

    // PUSH: gửi sau khi transaction đã lưu thành công
    if (pushInfo && pushInfo.status) {
      await notifyBookingStatus(pushInfo.userId, pushInfo.code, pushInfo.status, pushInfo.bookingId);
    }

    res.json({ success: true, result });
  } catch (e) {
    next(e);
  }
});

/** Tiền vào mà không gắn được đơn nào: admin cần liên hệ khách để hoàn tiền. */
const UNMATCHED = ["no_code", "not_found", "cancelled", "duplicate", "not_transfer"];

// GET /payments/sepay-unmatched: giao dịch SePay không gắn được đơn, mới nhất trước.
router.get(
  "/sepay-unmatched",
  requireUser,
  requireAdmin,
  async (req, res, next) => {
    try {
      // Chỉ lọc một trường nên không cần tạo index; sắp xếp ngay trong code
      const snap = await sepayEvents.where("result", "in", UNMATCHED).get();
      const list = snap.docs.map((d) => {
        const t = d.data();
        return {
          id: d.id,
          code: t.code || null,
          amount: t.amount,
          content: t.content || "",
          gateway: t.gateway || "",
          ref: t.ref || "",
          transactionDate: t.transactionDate || "",
          bookingId: t.bookingId || null,
          result: t.result,
          resultLabel: RESULT_LABEL[t.result],
          createdAt: t.createdAt ? t.createdAt.toDate().toISOString() : null,
        };
      });
      list.sort((a, b) => (b.createdAt || "").localeCompare(a.createdAt || ""));
      res.json(list);
    } catch (e) {
      next(e);
    }
  },
);

// GET /payments/bank-info: tài khoản nhận tiền để app tạo mã VietQR.
router.get("/bank-info", requireUser, (req, res, next) => {
  const { SEPAY_BANK, SEPAY_ACCOUNT_NUMBER, SEPAY_ACCOUNT_NAME } = process.env;
  if (!SEPAY_BANK || !SEPAY_ACCOUNT_NUMBER) {
    return next(new HttpError(503, "Chưa cấu hình tài khoản nhận tiền."));
  }
  res.json({
    bank: SEPAY_BANK,
    accountNumber: SEPAY_ACCOUNT_NUMBER,
    accountName: SEPAY_ACCOUNT_NAME || "",
  });
});

module.exports = router;