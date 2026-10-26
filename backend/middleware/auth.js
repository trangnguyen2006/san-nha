const { auth, db } = require("../firebase");

/** Bắt buộc đăng nhập: đọc ID token trong header Authorization: Bearer <token>. */
async function requireUser(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) {
    return res.status(401).json({ error: "Chưa đăng nhập." });
  }
  try {
    const decoded = await auth.verifyIdToken(token);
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
    return next();
  } catch (e) {
    return res
      .status(401)
      .json({ error: "Phiên đăng nhập không hợp lệ hoặc đã hết hạn." });
  }
}

/** Chỉ admin. Dùng sau requireUser. */
function requireAdmin(req, res, next) {
  if (!req.user || req.user.role !== "admin") {
    return res.status(403).json({ error: "Chỉ admin được làm việc này." });
  }
  return next();
}

module.exports = { requireUser, requireAdmin };
