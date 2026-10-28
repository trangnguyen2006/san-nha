const express = require("express");
const { db } = require("../firebase");
const { requireUser } = require("../middleware/auth");

const router = express.Router();
const users = db.collection("users");

const clean = (s) => (typeof s === "string" ? s.trim() : "");

// Đưa mọi kiểu gõ về dạng 0901234567
function normalizePhone(raw) {
  let p = clean(raw).replace(/[\s.\-()]/g, "");
  if (p.startsWith("+84")) p = "0" + p.slice(3);
  else if (p.startsWith("84") && p.length === 11) p = "0" + p.slice(2);
  else if (/^[1-9]\d{8}$/.test(p)) p = "0" + p;
  return p;
}
const phoneOk = (p) => /^0\d{9}$/.test(p);

// Số này đã có người khác dùng chưa (bỏ qua chính mình)
async function phoneTaken(phone, exceptUid) {
  const snap = await users.where("phone", "==", phone).limit(2).get();
  return snap.docs.some((d) => d.id !== exceptUid);
}

// POST /users/lookup: tra số điện thoại ra email (chưa đăng nhập nên đặt TRƯỚC requireUser)
router.post("/lookup", async (req, res, next) => {
  try {
    const phone = normalizePhone(req.body.phone);
    const notFound = { error: "Tài khoản hoặc mật khẩu không đúng." };
    if (!phoneOk(phone)) return res.status(404).json(notFound);
    const snap = await users.where("phone", "==", phone).limit(1).get();
    const email = snap.empty ? null : snap.docs[0].data().email;
    if (!email) return res.status(404).json(notFound);
    res.json({ email });
  } catch (e) {
    next(e);
  }
});

// Từ đây trở xuống đều cần đăng nhập
router.use(requireUser);

// GET /users/me: xem hồ sơ của mình
router.get("/me", (req, res) => {
  if (!req.user.hasProfile) {
    return res
      .status(404)
      .json({ error: "Chưa có hồ sơ, hãy hoàn tất đăng ký." });
  }
  const { uid, name, phone, email, role } = req.user;
  res.json({ uid, name, phone, email, role });
});

// POST /users/me: tạo hồ sơ sau khi đăng ký (luôn là khách)
router.post("/me", async (req, res, next) => {
  try {
    if (req.user.hasProfile) {
      return res.status(409).json({ error: "Tài khoản này đã có hồ sơ." });
    }
    const name = clean(req.body.name);
    const phone = normalizePhone(req.body.phone);
    if (!name) return res.status(400).json({ error: "Vui lòng nhập họ tên." });
    if (!phoneOk(phone)) {
      return res
        .status(400)
        .json({ error: "Số điện thoại gồm 10 số, bắt đầu bằng 0." });
    }
    if (await phoneTaken(phone, req.user.uid)) {
      return res
        .status(409)
        .json({ error: "Số điện thoại này đã có người sử dụng." });
    }
    const profile = {
      name,
      phone,
      email: req.user.email,
      role: "customer",
      createdAt: new Date(),
    };
    await users.doc(req.user.uid).set(profile);
    res.status(201).json({
      uid: req.user.uid,
      name,
      phone,
      email: profile.email,
      role: "customer",
    });
  } catch (e) {
    next(e);
  }
});

// PATCH /users/me: sửa họ tên, số điện thoại
router.patch("/me", async (req, res, next) => {
  try {
    if (!req.user.hasProfile) {
      return res.status(404).json({ error: "Chưa có hồ sơ." });
    }
    const update = {};
    if (req.body.name !== undefined) {
      const name = clean(req.body.name);
      if (!name)
        return res.status(400).json({ error: "Họ tên không được trống." });
      update.name = name;
    }
    if (req.body.phone !== undefined) {
      const phone = normalizePhone(req.body.phone);
      if (!phoneOk(phone)) {
        return res
          .status(400)
          .json({ error: "Số điện thoại gồm 10 số, bắt đầu bằng 0." });
      }
      if (await phoneTaken(phone, req.user.uid)) {
        return res
          .status(409)
          .json({ error: "Số điện thoại này đã có người sử dụng." });
      }
      update.phone = phone;
    }
    if (Object.keys(update).length === 0) {
      return res.status(400).json({ error: "Không có gì để cập nhật." });
    }
    await users.doc(req.user.uid).update(update);
    res.json({ uid: req.user.uid, ...update });
  } catch (e) {
    next(e);
  }
});

module.exports = router;
