require("dotenv").config();
const express = require("express");

const app = express();
app.use(express.json());

// Kiểm tra server còn sống
app.get("/health", (req, res) => res.json({ ok: true }));

// Các nhóm API
app.use("/venues", require("./routes/venues"));

// Gọi sai địa chỉ
app.use((req, res) => res.status(404).json({ error: "Không tìm thấy API." }));

// Lỗi không lường trước
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ error: "Lỗi máy chủ." });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Sân Nhà API đang chạy tại http://localhost:${PORT}`);
});
