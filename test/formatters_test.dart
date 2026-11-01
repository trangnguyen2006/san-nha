import 'package:flutter_test/flutter_test.dart';

import 'package:san_nha/core/formatters.dart';

void main() {
  test('formatMoney: thêm dấu chấm hàng nghìn và chữ đ', () {
    expect(formatMoney(80000), '80.000đ');
    expect(formatMoney(1250000), '1.250.000đ');
    expect(formatMoney(0), '0đ');
    expect(formatMoney(-80000), '-80.000đ');
  });

  test('formatMinutes: đổi số phút trong ngày ra giờ', () {
    expect(formatMinutes(780), '13:00');
    expect(formatMinutes(330), '05:30');
  });

  test('timeRangesText: gộp các khung giờ liền nhau', () {
    expect(timeRangesText([780, 840, 960]), '13:00–15:00, 16:00–17:00');
    expect(timeRangesText([960, 780]), '13:00–14:00, 16:00–17:00');
    expect(timeRangesText([]), '');
  });

  test('normalizeVi: bỏ dấu tiếng Việt để tìm kiếm', () {
    expect(normalizeVi('Phường Tây Thạnh'), 'phuong tay thanh');
    expect(normalizeVi('Đường'), 'duong');
  });

  test('initialsOf: lấy chữ cái đầu và cuối', () {
    expect(initialsOf('Quản Trị Viên Sân'), 'QS');
    expect(initialsOf('an'), 'A');
    expect(initialsOf('   '), '?');
  });

  test('fixedEndOf: lịch cố định kết thúc sau 1 tháng trừ 1 ngày', () {
    expect(fixedEndOf(DateTime(2026, 1, 15)), DateTime(2026, 2, 14));
    expect(fixedEndOf(DateTime(2026, 12, 1)), DateTime(2026, 12, 31));
  });
}
