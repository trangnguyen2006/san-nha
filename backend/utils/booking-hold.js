const { FieldValue } = require("firebase-admin/firestore");
const { db } = require("../firebase");
const { notifyBookingStatus } = require("../services/push"); // PUSH

const bookings = db.collection("bookings");
const locks = db.collection("slotLocks");
const tournamentsCol = db.collection("tournaments");

/** Giữ chỗ cho đơn chuyển khoản: app đếm ngược 5 phút, dư 1 phút cho mạng chậm. */
const HOLD_MS = 6 * 60 * 1000;

/**
 * Đơn chuyển khoản quá hạn giữ chỗ: còn chờ, chưa nhận tiền,
 * khách chưa bấm "Tôi đã thanh toán". Đơn thanh toán trực tiếp không hết hạn.
 */
function isExpired(b, now = Date.now()) {
  return (
    b.status === "pending" &&
    b.pay === "ck" &&
    b.paymentStatus === "unpaid" &&
    !b.claimedAt &&
    !!b.createdAt &&
    b.createdAt.toMillis() < now - HOLD_MS
  );
}

/** Hủy đơn trong transaction: mở lại khung giờ, trả suất giải. */
function release(tx, ref, b, cancelType) {
  tx.update(ref, {
    status: "cancelled",
    cancelType,
    decidedAt: FieldValue.serverTimestamp(),
  });
  (b.lockIds || []).forEach((lid) => tx.delete(locks.doc(lid)));
  if (b.type === "tournament" && b.tournamentId) {
    tx.update(tournamentsCol.doc(b.tournamentId), {
      left: FieldValue.increment(1),
    });
  }
}

/** Hủy một đơn nếu đã quá hạn (đọc lại trong transaction để không hủy nhầm). */
async function expireOne(ref) {
  let expired = null; // PUSH: đơn vừa bị hủy, để báo khách sau khi lưu xong
  await db.runTransaction(async (tx) => {
    expired = null; // transaction có thể chạy lại: xóa kết quả lần trước
    const snap = await tx.get(ref);
    if (snap.exists && isExpired(snap.data())) {
      release(tx, ref, snap.data(), "expired");
      expired = snap.data();
    }
  });
  // PUSH: chỉ gửi khi transaction đã lưu thành công
  if (expired) {
    await notifyBookingStatus(expired.userId, expired.code, "expired", ref.id);
  }
}

/**
 * Dọn mọi đơn quá hạn. Vercel không chạy ngầm được nên gọi hàm này
 * mỗi khi có người xem lịch trống, đặt mới hoặc xem đơn.
 * Lỗi thì chỉ ghi log: không được làm hỏng việc chính.
 */
async function expireStale() {
  try {
    const snap = await bookings.where("status", "==", "pending").get();
    const now = Date.now();
    const stale = snap.docs.filter((d) => isExpired(d.data(), now));
    await Promise.all(stale.map((d) => expireOne(d.ref)));
  } catch (e) {
    console.error("Không dọn được đơn quá hạn:", e.message);
  }
}

module.exports = { isExpired, release, expireOne, expireStale };