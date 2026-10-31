const { dayKey, isDayKey } = require("./dates");
const { HttpError } = require("./http-error");

const OPEN_HOUR = 5; // khung đầu 05:00
const CLOSE_HOUR = 22; // đóng cửa 22:00, khung cuối bắt đầu 21:00
const MIN_FIXED_SESSIONS = 12; // gói cố định tối thiểu 12 buổi
const MAX_CELLS = 200; // tối đa số ô (ngày x giờ) trong một đơn

const parseDayKey = (s) => {
  const [y, m, d] = s.split("-").map(Number);
  return new Date(y, m - 1, d);
};

/** 1 = Thứ 2 ... 7 = Chủ nhật */
const isoWeekday = (d) => (d.getDay() === 0 ? 7 : d.getDay());

/** Ngày lễ cố định: 1/1, 30/4, 1/5, 2/9 */
function isHoliday(d) {
  const m = d.getMonth() + 1;
  const day = d.getDate();
  return (
    (m === 1 && day === 1) ||
    (m === 4 && day === 30) ||
    (m === 5 && day === 1) ||
    (m === 9 && day === 2)
  );
}

const isWeekend = (d) => isoWeekday(d) >= 6;

/** Giá 1 giờ của một ngày. Đặt cố định luôn tính giá cố định. */
function priceFor(venue, d, fixed) {
  if (fixed) return venue.prices.fixed;
  if (isHoliday(d)) return venue.prices.holiday;
  if (isWeekend(d)) return venue.prices.weekend;
  return venue.prices.weekday;
}

/** Gói cố định kéo dài 1 tháng tính từ ngày bắt đầu. */
const endOfPackage = (start) =>
  new Date(start.getFullYear(), start.getMonth() + 1, start.getDate() - 1);

/** Các buổi của gói cố định. */
function sessionsOf(start, weekdays) {
  const end = endOfPackage(start);
  const out = [];
  for (
    let d = new Date(start);
    d <= end;
    d = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 1)
  ) {
    if (weekdays.includes(isoWeekday(d))) out.push(d);
  }
  return out;
}

/** Kiểm tra yêu cầu đặt sân và tính ra kế hoạch: các ngày, các giờ, tổng tiền. */
function planCourtBooking(venue, body, now = new Date()) {
  const { mode, start, court, hours, weekdays = [] } = body;

  if (venue.accepting === false) {
    throw new HttpError(400, "Sân đang tạm ngưng nhận khách.");
  }
  const p = venue.prices || {};
  if (!["weekday", "weekend", "holiday", "fixed"].every((k) => Number(p[k]) > 0)) {
    throw new HttpError(409, "Sân chưa có bảng giá, chưa đặt được.");
  }
  if (!["vl", "cd"].includes(mode)) {
    throw new HttpError(400, "mode phải là vl (vãng lai) hoặc cd (cố định).");
  }
  if (!isDayKey(start)) {
    throw new HttpError(400, "start phải có dạng YYYY-MM-DD.");
  }
  const c = Number(court);
  if (!Number.isInteger(c) || c < 1 || c > venue.courts) {
    throw new HttpError(400, `Sân con phải từ 1 đến ${venue.courts}.`);
  }
  if (!Array.isArray(hours) || hours.length === 0) {
    throw new HttpError(400, "Hãy chọn ít nhất một khung giờ.");
  }
  const hs = [...new Set(hours.map(Number))].sort((a, b) => a - b);
  if (
    hs.some((h) => !Number.isInteger(h) || h < OPEN_HOUR || h >= CLOSE_HOUR)
  ) {
    throw new HttpError(400, "Chỉ đặt được trong khung 05:00 – 22:00.");
  }

  const day0 = parseDayKey(start);
  const todayKey = dayKey(now);
  if (start < todayKey) {
    throw new HttpError(400, "Không đặt được ngày đã qua.");
  }
  if (
    mode === "vl" &&
    start === todayKey &&
    hs.some((h) => h <= now.getHours())
  ) {
    throw new HttpError(400, "Có khung giờ đã qua, hãy chọn lại.");
  }

  let wds = [];
  let days;
  if (mode === "vl") {
    days = [day0];
  } else {
    if (!Array.isArray(weekdays) || weekdays.length === 0) {
      throw new HttpError(400, "Hãy chọn thứ trong tuần cho gói cố định.");
    }
    wds = [...new Set(weekdays.map(Number))].sort((a, b) => a - b);
    if (wds.some((w) => !Number.isInteger(w) || w < 1 || w > 7)) {
      throw new HttpError(
        400,
        "weekdays gồm các số từ 1 (Thứ 2) đến 7 (Chủ nhật).",
      );
    }
    days = sessionsOf(day0, wds);
    if (days.length < MIN_FIXED_SESSIONS) {
      throw new HttpError(
        400,
        `Gói cố định cần ít nhất ${MIN_FIXED_SESSIONS} buổi, hiện mới có ${days.length} buổi. Hãy chọn thêm thứ trong tuần.`,
      );
    }
  }

  if (days.length * hs.length > MAX_CELLS) {
    throw new HttpError(400, "Đơn quá lớn, hãy chọn ít khung giờ hơn.");
  }

  const total = days.reduce(
    (sum, d) => sum + priceFor(venue, d, mode === "cd") * hs.length,
    0,
  );

  return {
    mode,
    court: c,
    hours: hs,
    weekdays: wds,
    days,
    start,
    end: dayKey(mode === "vl" ? day0 : endOfPackage(day0)),
    total,
  };
}

module.exports = {
  planCourtBooking,
  OPEN_HOUR,
  CLOSE_HOUR,
  MIN_FIXED_SESSIONS,
};
