/** Đọc sao kê: tìm dòng tiêu đề, lấy 4 cột cần thiết, tìm mã đơn SN + 7 số. */

const norm = (s) =>
  String(s ?? '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/gi, 'd')
    .toLowerCase()
    .replace(/\s+/g, ' ')
    .trim();

// Tên cột thường gặp trong sao kê các ngân hàng (đã bỏ dấu)
const COLUMN_NAMES = {
  amount: ['so tien ghi co', 'so tien vao', 'ghi co', 'so tien', 'credit', 'amount'],
  content: ['noi dung', 'mo ta', 'dien giai', 'description', 'remark'],
  time: ['thoi gian', 'ngay giao dich', 'ngay', 'date', 'time'],
  ref: ['ma giao dich', 'so tham chieu', 'ma tham chieu', 'so but toan', 'reference', 'ref'],
};

/** Giá trị ô của ExcelJS có thể là chữ, số, ngày, rich text, công thức. */
function cellValue(v) {
  if (v === null || v === undefined) return null;
  if (v instanceof Date) return v;
  if (typeof v === 'object') {
    if (Array.isArray(v.richText)) return v.richText.map((t) => t.text).join('');
    if ('result' in v) return v.result;
    if ('text' in v) return v.text;
  }
  return v;
}

/** "160.000", "160,000", "160000.00", 160000 -> 160000. Tiền ra ("-160.000", "(160.000)") -> số âm. */
function toAmount(v) {
  v = cellValue(v);
  if (typeof v === 'number') return Math.round(v);
  let s = String(v ?? '').trim();
  if (!s) return null;
  const negative = /^-|^\(.*\)$/.test(s);
  s = s.replace(/[.,]\d{2}\)?$/, ''); // bỏ phần lẻ ",00" / ".00"
  const digits = s.replace(/[^\d]/g, '');
  if (!digits) return null;
  return negative ? -Number(digits) : Number(digits);
}

function toText(v) {
  v = cellValue(v);
  if (v instanceof Date) {
    const p = (n) => String(n).padStart(2, '0');
    return `${p(v.getDate())}/${p(v.getMonth() + 1)}/${v.getFullYear()} ${p(v.getHours())}:${p(v.getMinutes())}`;
  }
  return v === null || v === undefined ? '' : String(v).trim();
}

/** Tìm dòng tiêu đề trong 20 dòng đầu: phải có ít nhất cột Số tiền và Nội dung. */
function findHeader(grid) {
  const limit = Math.min(grid.length, 21);
  for (let r = 0; r < limit; r++) {
    const cells = (grid[r] || []).map((c) => norm(toText(c)));
    const cols = {};
    const used = new Set();
    for (const [key, names] of Object.entries(COLUMN_NAMES)) {
      for (const name of names) {
        const idx = cells.findIndex((c, i) => !used.has(i) && c && c.includes(name));
        if (idx >= 0) {
          cols[key] = idx;
          used.add(idx);
          break;
        }
      }
    }
    if (cols.amount !== undefined && cols.content !== undefined) return { row: r, cols };
  }
  return null;
}

const CODE_RE = /SN\d{7}/g;

/**
 * grid: mảng các dòng, grid[r][c] là giá trị ô (r, c bắt đầu từ 0).
 * Trả về các giao dịch tiền vào (số tiền > 0).
 */
function readStatement(grid) {
  const header = findHeader(grid);
  if (!header) return null;
  const { row, cols } = header;
  const out = [];
  for (let r = row + 1; r < grid.length; r++) {
    const line = grid[r] || [];
    const content = toText(line[cols.content]);
    const amount = toAmount(line[cols.amount]);
    // Dòng trống, hoặc không phải tiền vào (tiền ra / không có số tiền ghi có) -> bỏ qua,
    // để giao dịch chuyển đi có ghi mã SN không bị tính là khách đã trả.
    if (amount === null || amount <= 0) continue;
    const codes = [...new Set(content.toUpperCase().match(CODE_RE) || [])];
    out.push({
      row: r + 1, // số dòng như trong Excel (giả sử grid bắt đầu từ dòng 1)
      time: cols.time !== undefined ? toText(line[cols.time]) : '',
      amount,
      content,
      ref: cols.ref !== undefined ? toText(line[cols.ref]) : '',
      code: codes[0] || null,
    });
  }
  return out;
}

module.exports = { readStatement, cellValue };
