const express = require("express");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");
const { dayKey, isDayKey, tournamentStatus } = require("../utils/dates");
const { expireStale } = require("../utils/booking-hold");

const router = express.Router();
const tournaments = db.collection("tournaments");

const SPORTS = ["cl", "pb", "bd", "tn"];

/** Gắn thêm trạng thái để app khỏi phải tự tính. */
const withStatus = (id, data) => ({
  id,
  ...data,
  status: tournamentStatus(data),
});

// GET /tournaments: giải chưa diễn ra. Thêm ?all=1 để lấy tất cả.
router.get("/", async (req, res, next) => {
  try {
    await expireStale(); // trả suất của đăng ký quá hạn để "còn x suất" đúng
    let q = tournaments.orderBy("date");
    if (req.query.all !== "1") {
      q = tournaments.where("date", ">=", dayKey()).orderBy("date");
    }
    const snap = await q.get();
    res.json(snap.docs.map((d) => withStatus(d.id, d.data())));
  } catch (e) {
    next(e);
  }
});

// GET /tournaments/:id: chi tiết một giải
router.get("/:id", async (req, res, next) => {
  try {
    await expireStale();
    const doc = await tournaments.doc(req.params.id).get();
    if (!doc.exists)
      return res.status(404).json({ error: "Không tìm thấy giải." });
    res.json(withStatus(doc.id, doc.data()));
  } catch (e) {
    next(e);
  }
});

// POST /tournaments: admin tạo giải
router.post("/", requireUser, requireAdmin, async (req, res, next) => {
  try {
    const b = req.body;
    const s = (v) => (typeof v === "string" ? v.trim() : "");
    const t = {
      name: s(b.name),
      sport: b.sport,
      venueId: s(b.venueId),
      date: b.date,
      deadline: b.deadline,
      prize: s(b.prize),
      fee: Number(b.fee),
      slots: Number(b.slots),
      format: s(b.format),
    };

    const errors = [];
    if (!t.name) errors.push("Thiếu tên giải.");
    if (!SPORTS.includes(t.sport))
      errors.push("Môn phải là cl, pb, bd hoặc tn.");
    if (!isDayKey(t.date)) errors.push("Ngày thi đấu phải có dạng YYYY-MM-DD.");
    if (!isDayKey(t.deadline))
      errors.push("Hạn đăng ký phải có dạng YYYY-MM-DD.");
    if (isDayKey(t.date) && isDayKey(t.deadline)) {
      if (t.deadline >= t.date)
        errors.push("Hạn đăng ký phải trước ngày thi đấu.");
      if (t.deadline < dayKey())
        errors.push("Hạn đăng ký không được ở quá khứ.");
    }
    if (!Number.isInteger(t.slots) || t.slots < 2)
      errors.push("Số suất phải là số nguyên, tối thiểu 2.");
    if (!Number.isInteger(t.fee) || t.fee < 0)
      errors.push("Lệ phí phải là số nguyên không âm.");
    if (!t.format) errors.push("Thiếu thể thức.");

    // Sân tổ chức phải tồn tại và đúng môn
    if (t.venueId) {
      const venue = await db.collection("venues").doc(t.venueId).get();
      if (!venue.exists) errors.push("Không tìm thấy sân tổ chức.");
      else if (venue.data().sport !== t.sport)
        errors.push("Sân tổ chức không đúng môn của giải.");
    } else {
      errors.push("Thiếu sân tổ chức.");
    }

    if (errors.length) return res.status(400).json({ error: errors.join(" ") });

    const data = { ...t, left: t.slots };
    const ref = await tournaments.add(data);
    res.status(201).json(withStatus(ref.id, data));
  } catch (e) {
    next(e);
  }
});

module.exports = router;
