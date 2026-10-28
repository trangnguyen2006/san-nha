const { auth, db } = require("../firebase");

/** Bắt buộc đăng nhập: đọc ID token trong header Authorization: Bearer <token>. */
async function requireUser(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) {
    return res.status(401).json({ error: "Chưa đăng nhập." });
  }

  // 1) Token sai / hết hạn -> 401
  let decoded;
  try {
    decoded = await auth.verifyIdToken(token);
  } catch (e) {
    return res
      .status(401)
      .json({ error: "Phiên đăng nhập không hợp lệ hoặc đã hết hạn." });
  }

  // 2) Lỗi đọc Firestore -> chuyển cho bộ xử lý lỗi chung (500)
  try {
    const snap = await db.collection("users").doc(decoded.uid).get();
    const profile = snap.exists ? snap.data() : {};
    req.user = {
      uid: decoded.uid,
      email: decoded.email || profile.email || "",
      name: profile.name || "",
      phone: profile.phone || "",
      role: profile.role || "customer",
      hasProfile: snap.exists,
    };
  } catch (e) {
    return next(e);
  }
  return next();
}

/** Chỉ admin. Dùng sau requireUser. */
function requireAdmin(req, res, next) {
  if (!req.user || req.user.role !== "admin") {
    return res.status(403).json({ error: "Chỉ admin được làm việc này." });
  }
  return next();
}

module.exports = { requireUser, requireAdmin };
