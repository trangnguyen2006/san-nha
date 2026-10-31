const express = require("express");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");

const router = express.Router();
const venues = db.collection("venues");

const SPORTS = ["cl", "pb", "bd", "tn"];
const PRICE_LABELS = {
  weekday: "ngày thường",
  weekend: "cuối tuần",
  holiday: "ngày lễ",
  fixed: "đặt cố định",
};

/** Đọc và kiểm tra dữ liệu sân gửi lên. */
function readVenue(body) {
  const s = (v) => (typeof v === "string" ? v.trim() : "");
  const errors = [];
  const v = {
    name: s(body.name),
    sport: body.sport,
    street: s(body.street),
    ward: s(body.ward),
    phone: s(body.phone),
    courts: Number(body.courts),
    prices: {},
    images: Array.isArray(body.images)
      ? body.images.filter((x) => typeof x === "string")
      : [],
    lat: typeof body.lat === "number" ? body.lat : null,
    lng: typeof body.lng === "number" ? body.lng : null,
  };
  if (!v.name) errors.push("Thiếu tên sân.");
  if (!SPORTS.includes(v.sport)) errors.push("Môn phải là cl, pb, bd hoặc tn.");
  if (!v.street) errors.push("Thiếu số nhà và đường.");
  if (!v.ward) errors.push("Thiếu phường.");
  if (!/^0\d{9}$/.test(v.phone.replace(/\s/g, ""))) {
    errors.push("Số điện thoại gồm 10 số, bắt đầu bằng 0.");
  }
  if (!Number.isInteger(v.courts) || v.courts < 1 || v.courts > 5) {
    errors.push("Số sân con từ 1 đến 5.");
  }
  const p = body.prices || {};
  for (const [key, label] of Object.entries(PRICE_LABELS)) {
    const n = Number(p[key]);
    if (!Number.isInteger(n) || n <= 0)
      errors.push(`Giá ${label} phải là số nguyên dương.`);
    v.prices[key] = n;
  }
  return { venue: v, errors };
}

// GET /venues: danh sách sân (ai cũng xem được)
router.get("/", async (req, res, next) => {
  try {
    const snap = await venues.orderBy("name").get();
    res.json(snap.docs.map((d) => ({ id: d.id, ...d.data() })));
  } catch (e) {
    next(e);
  }
});

// GET /venues/:id: chi tiết một sân
router.get("/:id", async (req, res, next) => {
  try {
    const doc = await venues.doc(req.params.id).get();
    if (!doc.exists)
      return res.status(404).json({ error: "Không tìm thấy sân." });
    res.json({ id: doc.id, ...doc.data() });
  } catch (e) {
    next(e);
  }
});

// POST /venues: admin thêm sân
router.post("/", requireUser, requireAdmin, async (req, res, next) => {
  try {
    const { venue, errors } = readVenue(req.body);
    if (errors.length) return res.status(400).json({ error: errors.join(" ") });
    const ref = await venues.add({ ...venue, accepting: true });
    res.status(201).json({ id: ref.id, ...venue, accepting: true });
  } catch (e) {
    next(e);
  }
});

// PUT /venues/:id: admin sửa sân (giữ nguyên trạng thái nhận khách)
router.put("/:id", requireUser, requireAdmin, async (req, res, next) => {
  try {
    const ref = venues.doc(req.params.id);
    const doc = await ref.get();
    if (!doc.exists)
      return res.status(404).json({ error: "Không tìm thấy sân." });
    const { venue, errors } = readVenue(req.body);
    if (errors.length) return res.status(400).json({ error: errors.join(" ") });
    const data = { ...venue, accepting: doc.data().accepting !== false };
    await ref.set(data, { merge: true }); // giữ các trường khác ngoài form
    res.json({ id: ref.id, ...data });
  } catch (e) {
    next(e);
  }
});

// PATCH /venues/:id/accepting: admin bật / tắt nhận khách
router.patch(
  "/:id/accepting",
  requireUser,
  requireAdmin,
  async (req, res, next) => {
    try {
      const { accepting } = req.body;
      if (typeof accepting !== "boolean") {
        return res
          .status(400)
          .json({ error: "accepting phải là true hoặc false." });
      }
      const ref = venues.doc(req.params.id);
      if (!(await ref.get()).exists) {
        return res.status(404).json({ error: "Không tìm thấy sân." });
      }
      await ref.update({ accepting });
      res.json({ id: req.params.id, accepting });
    } catch (e) {
      next(e);
    }
  },
);

module.exports = router;
