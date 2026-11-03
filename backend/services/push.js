// services/push.js  (FILE MỚI)
// Gửi thông báo đẩy qua Firebase Cloud Messaging (FCM).
// Hàm KHÔNG BAO GIỜ throw: gửi lỗi chỉ ghi log, không làm hỏng việc chính
// (duyệt đơn, đối soát, webhook SePay...).
const { getMessaging } = require("firebase-admin/messaging");
const { db } = require("../firebase");

// Mỗi máy (token) là một document, id = token, lưu uid của người đang đăng nhập.
// Lưu riêng, KHÔNG ghi vào "users": requireUser coi "users/{uid}" tồn tại là đã có hồ sơ.
const tokensCol = db.collection("fcmTokens");

// Nội dung thông báo theo trạng thái đơn
const BOOKING_MESSAGES = {
  approved: {
    title: "Đơn đã được duyệt",
    body: (code) => `Đơn ${code} đã được duyệt. Hẹn gặp bạn ở sân!`,
  },
  paid: {
    title: "Đã nhận tiền",
    body: (code) => `Sân Nhà đã nhận đủ tiền cho đơn ${code}.`,
  },
  mismatch: {
    title: "Số tiền chưa khớp",
    body: (code) =>
      `Đã nhận tiền cho đơn ${code} nhưng số tiền chưa khớp. Admin sẽ kiểm tra và liên hệ bạn.`,
  },
  rejected: {
    title: "Đơn bị từ chối",
    body: (code) => `Đơn ${code} đã bị từ chối. Mở app để xem chi tiết.`,
  },
  cancelled: {
    title: "Đơn đã bị hủy",
    body: (code) => `Đơn ${code} đã bị hủy. Mở app để xem chi tiết.`,
  },
  expired: {
    title: "Đơn đã tự hủy",
    body: (code) => `Đơn ${code} đã tự hủy do quá hạn thanh toán.`,
  },
};

// Lỗi này nghĩa là token hết hạn hoặc app đã bị gỡ -> xóa token
const DEAD_TOKEN = [
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
  "messaging/invalid-argument",
];

/** Gửi thông báo tới mọi máy đang đăng nhập tài khoản uid. */
async function sendPushToUser(uid, { title, body, data = {} }) {
  if (!uid) return;
  try {
    const snap = await tokensCol.where("uid", "==", uid).get();
    const tokens = snap.docs.map((d) => d.id);
    if (!tokens.length) return; // người dùng chưa bật thông báo -> bỏ qua

    // Phần data của FCM chỉ nhận chuỗi
    const stringData = {};
    for (const [k, v] of Object.entries(data)) {
      if (v !== undefined && v !== null) stringData[k] = String(v);
    }

    const res = await getMessaging().sendEachForMulticast({
      tokens,
      notification: { title, body },
      data: stringData,
      // Kênh "san_nha_alerts" do app tạo: bật lên đầu màn hình, có âm thanh
      android: {
        priority: "high",
        notification: { channelId: "san_nha_alerts", sound: "default" },
      },
    });

    // Dọn token chết
    const dead = [];
    res.responses.forEach((r, i) => {
      if (!r.success && r.error && DEAD_TOKEN.includes(r.error.code)) {
        dead.push(tokens[i]);
      }
    });
    await Promise.all(dead.map((t) => tokensCol.doc(t).delete()));
  } catch (e) {
    console.error("[push] Gửi thông báo thất bại:", e.code || e.message);
  }
}

/** Báo cho khách khi trạng thái đơn thay đổi. status: một khóa của BOOKING_MESSAGES. */
async function notifyBookingStatus(uid, code, status, bookingId) {
  const msg = BOOKING_MESSAGES[status];
  if (!msg) return;
  await sendPushToUser(uid, {
    title: msg.title,
    body: msg.body(code),
    data: { type: "booking", status, bookingId, code },
  });
}

module.exports = { tokensCol, sendPushToUser, notifyBookingStatus };