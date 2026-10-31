const express = require("express");
const multer = require("multer");
const ExcelJS = require("exceljs");
const { FieldValue } = require("firebase-admin/firestore");
const { db } = require("../firebase");
const { requireUser, requireAdmin } = require("../middleware/auth");
const { HttpError } = require("../utils/http-error");
const { readStatement } = require("../utils/statement");

const router = express.Router();
const bookings = db.collection("bookings");

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 4 * 1024 * 1024 }, // tối đa 4MB (giới hạn của Vercel)
});

/** Nhận file ở trường "file", lỗi thì báo tiếng Việt. */
function receiveFile(req, res, next) {
  upload.single("file")(req, res, (err) => {
    if (err) {
      console.error("Lỗi multer:", err.code, err.message); // ← thêm dòng này
      return next(
        new HttpError(
          400,
          err.code === "LIMIT_FILE_SIZE"
            ? "File quá lớn (tối đa 4MB)."
            : "Không đọc được file tải lên.",
        ),
      );
    }
    next();
  });
}

const RESULT_LABEL = {
  matched: "Khớp, đã nhận tiền và duyệt đơn",
  mismatch: "Lệch số tiền",
  not_found: "Không có đơn này",
  no_code: "Không có mã đơn, bỏ qua",
  not_transfer: "Đơn chọn thanh toán trực tiếp",
  cancelled: "Đơn đã hủy, cần liên hệ khách",
  duplicate: "Đơn đã nhận tiền trước đó",
};

/** Đọc sheet đầu tiên của file .xlsx thành mảng 2 chiều. */
async function loadGrid(buffer) {
  const wb = new ExcelJS.Workbook();
  try {
    await wb.xlsx.load(buffer);
  } catch (e) {
    throw new HttpError(400, "File không phải Excel .xlsx hợp lệ.");
  }
  const ws = wb.worksheets[0];
  if (!ws) throw new HttpError(400, "File Excel không có sheet nào.");
  const raw = ws.getSheetValues(); // raw[dòng][cột], bắt đầu từ 1
  const grid = [];
  for (let r = 1; r < raw.length; r++) {
    grid.push(Array.isArray(raw[r]) ? raw[r].slice(1) : []);
  }
  return grid;
}

/** Tìm các đơn theo mã (Firestore cho tối đa 30 giá trị mỗi lần "in"). */
async function findBookingsByCode(codes) {
  const map = new Map();
  for (let i = 0; i < codes.length; i += 30) {
    const snap = await bookings
      .where("code", "in", codes.slice(i, i + 30))
      .get();
    snap.docs.forEach((d) =>
      map.set(d.get("code"), { ref: d.ref, id: d.id, data: d.data() }),
    );
  }
  return map;
}

/** Ghi một dòng sao kê vào đơn. Trả về kết quả cuối (theo trạng thái đơn lúc ghi). */
function applyPayment({ ref, row }) {
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return "not_found";
    const b = snap.data();
    if (b.pay !== "ck") return "not_transfer";
    if (b.status === "cancelled") return "cancelled";
    if (b.paymentStatus === "received") return "duplicate";

    const matched = row.amount === b.total;
    tx.update(ref, {
      paymentStatus: matched ? "received" : "mismatch",
      paidAmount: row.amount,
      paymentRef: row.ref || null,
      paymentNote: row.content,
      paidAt: FieldValue.serverTimestamp(),
      // Khớp đúng tiền thì tự duyệt đơn đang chờ; lệch tiền vẫn duyệt tay
      ...(matched && b.status === "pending"
        ? { status: "approved", decidedAt: FieldValue.serverTimestamp() }
        : {}),
    });
    return matched ? "matched" : "mismatch";
  });
}

// POST /payments/import  (admin, multipart/form-data, trường "file" là file .xlsx)
router.post(
  "/import",
  requireUser,
  requireAdmin,
  receiveFile,
  async (req, res, next) => {
    try {
      if (!req.file)
        throw new HttpError(
          400,
          'Hãy chọn file Excel (.xlsx) ở trường "file".',
        );
      if (!/\.xlsx$/i.test(req.file.originalname || "")) {
        throw new HttpError(400, "Chỉ nhận file .xlsx.");
      }

      const rows = readStatement(await loadGrid(req.file.buffer));
      if (!rows) {
        throw new HttpError(
          400,
          'Không tìm thấy cột "Số tiền" và "Nội dung" trong file.',
        );
      }

      const codes = [...new Set(rows.map((r) => r.code).filter(Boolean))];
      const found = await findBookingsByCode(codes);

      const seen = new Set(); // mã đã xử lý trong file này
      const updates = []; // { index, ref, row } các dòng cần ghi vào đơn
      const results = rows.map((r, index) => {
        const b = r.code ? found.get(r.code) : null;
        let result;
        if (!r.code) result = "no_code";
        else if (!b) result = "not_found";
        else if (b.data.pay !== "ck") result = "not_transfer";
        else if (b.data.status === "cancelled") result = "cancelled";
        else if (seen.has(r.code) || b.data.paymentStatus === "received")
          result = "duplicate";
        else if (r.amount === b.data.total) result = "matched";
        else result = "mismatch";

        if (r.code) seen.add(r.code);

        if (result === "matched" || result === "mismatch") {
          updates.push({ index, ref: b.ref, row: r });
        }

        return {
          row: r.row,
          time: r.time,
          amount: r.amount,
          content: r.content,
          ref: r.ref,
          code: r.code,
          bookingId: b ? b.id : null,
          expected: b ? b.data.total : null,
          customer: b ? b.data.userName : null,
          result,
          resultLabel: RESULT_LABEL[result],
        };
      });

      // Ghi vào từng đơn trong transaction riêng: đọc lại đơn ngay lúc ghi,
      // phòng admin vừa hủy / từ chối đơn trong lúc đang đối soát.
      const finals = await Promise.all(updates.map(applyPayment));
      updates.forEach((u, i) => {
        results[u.index].result = finals[i];
        results[u.index].resultLabel = RESULT_LABEL[finals[i]];
      });

      const summary = { total: results.length };
      for (const key of Object.keys(RESULT_LABEL)) {
        summary[key] = results.filter((x) => x.result === key).length;
      }

      // Lưu lịch sử đối soát
      await db.collection("paymentImports").add({
        fileName: req.file.originalname,
        by: req.user.uid,
        createdAt: FieldValue.serverTimestamp(),
        summary,
      });

      res.json({ summary, rows: results });
    } catch (e) {
      next(e);
    }
  },
);

module.exports = router;
