// App gửi FCM token lên để server biết gửi thông báo tới máy nào.
const express = require("express");
const { FieldValue } = require("firebase-admin/firestore");
const { requireUser } = require("../middleware/auth");
const { HttpError } = require("../utils/http-error");
const { tokensCol } = require("../services/push");

const router = express.Router();

function readToken(req) {
  const { token } = req.body;
  if (typeof token !== "string" || token.length < 20 || token.length > 4096) {
    throw new HttpError(400, "FCM token không hợp lệ.");
  }
  return token;
}

// POST /push/token  body: { "token": "..." }
// App gọi sau khi đăng nhập (và mỗi khi token đổi).
router.post("/token", requireUser, async (req, res, next) => {
  try {
    const token = readToken(req);
    // id = token: một máy chỉ gắn với tài khoản đăng nhập sau cùng
    await tokensCol.doc(token).set({
      uid: req.user.uid,
      updatedAt: FieldValue.serverTimestamp(),
    });
    res.json({ ok: true });
  } catch (e) {
    next(e);
  }
});

// App gọi TRƯỚC khi đăng xuất, để máy này thôi nhận thông báo của tài khoản cũ.
// Có 2 địa chỉ cùng làm một việc: DELETE /push/token và POST /push/token/remove
// (app dùng bản POST vì ApiClient chưa có hàm delete).  body: { "token": "..." }
async function removeToken(req, res, next) {
  try {
    const token = readToken(req);
    const ref = tokensCol.doc(token);
    const snap = await ref.get();
    if (snap.exists && snap.get("uid") === req.user.uid) await ref.delete();
    res.json({ ok: true });
  } catch (e) {
    next(e);
  }
}
router.delete("/token", requireUser, removeToken);
router.post("/token/remove", requireUser, removeToken);

module.exports = router;