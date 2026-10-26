const express = require("express");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");

const router = express.Router();
const venues = db.collection("venues");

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
