import '../models/venue.dart';

const int openHour = 5; // khung đầu tiên 05:00
const int closeHour = 22; // đóng cửa 22:00, khung cuối bắt đầu 21:00
const int minFixedSessions = 12; // gói cố định tối thiểu 12 buổi
const int maxCourts = 5; // mỗi sân tối đa 5 sân con

/// Ngày lễ cố định: 1/1, 30/4, 1/5, 2/9.
bool isHoliday(DateTime d) =>
    (d.month == 1 && d.day == 1) ||
    (d.month == 4 && d.day == 30) ||
    (d.month == 5 && d.day == 1) ||
    (d.month == 9 && d.day == 2);

bool isWeekend(DateTime d) =>
    d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

/// Giá 1 giờ của một ngày. Đặt cố định luôn tính giá cố định.
int priceFor(Venue v, DateTime day, {bool fixed = false}) {
  if (fixed) return v.prices.fixed;
  if (isHoliday(day)) return v.prices.holiday;
  if (isWeekend(day)) return v.prices.weekend;
  return v.prices.weekday;
}

/// Gói cố định kéo dài 1 tháng tính từ ngày bắt đầu.
DateTime endOfPackage(DateTime start) => DateTime(
  start.year,
  start.month + 1,
  start.day,
).subtract(const Duration(days: 1));

/// Các buổi của gói cố định.
/// weekdays theo chuẩn Dart: 1 = Thứ 2 ... 6 = Thứ 7, 7 = Chủ nhật.
List<DateTime> sessionsOf(DateTime start, List<int> weekdays) {
  final s = DateTime(start.year, start.month, start.day);
  final end = endOfPackage(s);
  final out = <DateTime>[];
  for (var d = s; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
    if (weekdays.contains(d.weekday)) out.add(d);
  }
  return out;
}
