// Các hàm định dạng dùng chung (tiền, ngày, giờ, bỏ dấu tiếng Việt).

String two(int n) => n.toString().padLeft(2, '0');

/// 80000 -> "80.000đ"
String formatMoney(num value) {
  final s = value.round().abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${value < 0 ? '-' : ''}${buf}đ';
}

String formatDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';
String formatDayMonth(DateTime d) => '${two(d.day)}/${two(d.month)}';
String formatHourMinute(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

/// 780 (phút) -> "13:00"
String formatMinutes(int m) => '${two(m ~/ 60)}:${two(m % 60)}';

/// Thứ trong tuần, index 0 = Thứ hai ... 6 = Chủ nhật
const List<String> kWeekdayShort = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
const List<String> kWeekdayLong = ['Thứ hai', 'Thứ ba', 'Thứ tư', 'Thứ năm', 'Thứ sáu', 'Thứ bảy', 'Chủ nhật'];

String weekdayLong(DateTime d) => kWeekdayLong[d.weekday - 1];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime today() => dateOnly(DateTime.now());
DateTime addDays(int n) {
  final t = today();
  return DateTime(t.year, t.month, t.day + n);
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Lịch cố định: kết thúc sau đúng 1 tháng (trừ 1 ngày)
DateTime fixedEndOf(DateTime start) => DateTime(start.year, start.month + 1, start.day - 1);

/// Các buổi của lịch cố định (weekdays: 0 = T2 ... 6 = CN)
List<DateTime> sessionsOf(DateTime start, List<int> weekdays) {
  final out = <DateTime>[];
  final end = fixedEndOf(start);
  for (var t = dateOnly(start); !t.isAfter(end); t = DateTime(t.year, t.month, t.day + 1)) {
    if (weekdays.contains(t.weekday - 1)) out.add(t);
  }
  return out;
}

/// [780, 840, 960] -> "13:00–15:00, 16:00–17:00"
String timeRangesText(List<int> slots, {int step = 60, String sep = '–'}) {
  final a = [...slots]..sort();
  final out = <String>[];
  int? s;
  int? p;
  for (final m in a) {
    if (s == null) {
      s = m;
      p = m;
    } else if (m == p! + step) {
      p = m;
    } else {
      out.add('${formatMinutes(s)}$sep${formatMinutes(p + step)}');
      s = m;
      p = m;
    }
  }
  if (s != null) out.add('${formatMinutes(s)}$sep${formatMinutes(p! + step)}');
  return out.join(', ');
}

const Map<String, String> _vnGroups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

/// "Phường Tây Thạnh" -> "phuong tay thanh" (để tìm kiếm không dấu)
String normalizeVi(String s) {
  final lower = s.toLowerCase();
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    var out = ch;
    _vnGroups.forEach((k, v) {
      if (v.contains(ch)) out = k;
    });
    b.write(out);
  }
  return b.toString();
}

/// Lấy chữ cái đầu: "Quản Trị Viên Sân" -> "QS"
String initialsOf(String name) {
  final w = name.trim().split(RegExp(r'\s+'));
  if (w.isEmpty || w.first.isEmpty) return '?';
  final first = w.first[0];
  final last = w.length > 1 ? w.last[0] : '';
  return (first + last).toUpperCase();
}