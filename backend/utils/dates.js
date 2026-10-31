/** Ngày dạng 'YYYY-MM-DD' theo giờ máy chủ (giờ Việt Nam). */
function dayKey(d = new Date()) {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, "0");
  const day = String(d.getDate()).padStart(2, "0");
  return `${y}-${m}-${day}`;
}

/** Kiểm tra chuỗi có đúng dạng 'YYYY-MM-DD' và là ngày có thật. */
function isDayKey(s) {
  if (typeof s !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(s)) return false;
  const [y, m, d] = s.split("-").map(Number);
  const dt = new Date(y, m - 1, d);
  return (
    dt.getFullYear() === y && dt.getMonth() === m - 1 && dt.getDate() === d
  );
}

/** Trạng thái giải: open | closed | full | past. */
/** Giải thiếu dữ liệu (không có ngày, hạn, số suất) thì không cho đăng ký. */
function tournamentStatus(t, today = dayKey()) {
  if (!isDayKey(t.date) || t.date < today) return "past";
  if (!isDayKey(t.deadline) || t.deadline < today) return "closed";
  if (!(Number(t.left) > 0)) return "full";
  return "open";
}

module.exports = { dayKey, isDayKey, tournamentStatus };
