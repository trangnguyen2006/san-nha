// Giờ Việt Nam cho mọi rule theo ngày/giờ. Vercel chạy UTC và không cho đặt TZ ở dashboard.
process.env.TZ = "Asia/Ho_Chi_Minh";

require("dotenv").config();
const express = require("express");
const { HttpError } = require("./utils/http-error");

const app = express();
app.use(express.json());
app.use(express.static(require("path").join(__dirname, "public")));

// Express 5: không gửi body thì req.body là undefined -> đổi thành {}
app.use((req, res, next) => {
  if (req.body === undefined) req.body = {};
  next();
});

// Kiểm tra server còn sống
app.get("/health", (req, res) => res.json({ ok: true }));

// Các nhóm API
app.use("/venues", require("./routes/venues"));
app.use("/users", require("./routes/users"));
app.use("/tournaments", require("./routes/tournaments"));
app.use("/bookings", require("./routes/bookings"));
app.use("/payments", require("./routes/payments"));
app.use("/push", require("./routes/push")); // PUSH: lưu / xóa FCM token
// Gọi sai địa chỉ
app.use((req, res) => res.status(404).json({ error: "Không tìm thấy API." }));

// Xử lý lỗi
app.use((err, req, res, next) => {
  // Lỗi nghiệp vụ: trả đúng mã và câu tiếng Việt
  if (err instanceof HttpError) {
    return res.status(err.status).json({ error: err.message });
  }
  // Lỗi đọc body của express.json (câu gốc tiếng Anh, không hiện cho người dùng)
  if (err.type === "entity.parse.failed") {
    return res.status(400).json({ error: "Dữ liệu gửi lên không đúng định dạng." });
  }
  if (err.type === "entity.too.large") {
    return res.status(413).json({ error: "Dữ liệu gửi lên quá lớn." });
  }
  if (err.status >= 400 && err.status < 500) {
    return res.status(err.status).json({ error: "Yêu cầu không hợp lệ." });
  }
  // Lỗi không lường trước
  console.error(err);
  res.status(500).json({ error: "Lỗi máy chủ." });
});

const PORT = process.env.PORT || 3000;

// Chạy trên máy mình (npm run dev): tự mở cổng.
// Chạy trên Vercel: Vercel tự lo, chỉ cần export app.
if (require.main === module) {
  app.listen(PORT, (err) => {
    if (err) {
      console.error(`Không mở được cổng ${PORT}: ${err.message}`);
      console.error("Có thể một server khác đang chạy. Tắt nó rồi chạy lại.");
      process.exit(1);
    }
    console.log(`Sân Nhà API đang chạy tại http://localhost:${PORT}`);
  });
}

module.exports = app;