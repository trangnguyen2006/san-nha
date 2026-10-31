/// Đổi DateTime thành chuỗi 'YYYY-MM-DD' (kiểu ngày API dùng).
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Đổi chuỗi 'YYYY-MM-DD' thành DateTime.
DateTime parseDay(String s) => DateTime.parse(s);

/// Hiển thị dạng dd/MM/yyyy cho người dùng.
/// Chuỗi sai định dạng thì trả nguyên chuỗi (không làm vỡ màn hình).
String showDay(String s) {
  if (s.isEmpty) return '';
  final d = DateTime.tryParse(s);
  if (d == null) return s;
  return '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';
}
