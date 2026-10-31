import 'package:shared_preferences/shared_preferences.dart';

/// Tìm kiếm gần đây ở màn Bản đồ, lưu trên máy (shared_preferences):
/// tắt app mở lại vẫn còn. Mới nhất ở đầu, tối đa [max] mục.
class RecentSearches {
  RecentSearches._();

  static const max = 8;
  static const _prefsKey = 'map_recent_searches';

  /// Danh sách hiện tại (mới nhất ở đầu).
  static final List<String> items = [];
  static bool _loaded = false;

  /// Đọc từ máy một lần. Lỗi thì coi như chưa có gì.
  static Future<void> load() async {
    if (_loaded) return;
    try {
      final p = await SharedPreferences.getInstance();
      items
        ..clear()
        ..addAll(p.getStringList(_prefsKey) ?? const []);
    } catch (_) {
      // không đọc được thì để trống
    }
    _loaded = true;
  }

  /// Thêm một từ khóa lên đầu (trùng thì đưa lên đầu, không lặp).
  static void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    items.removeWhere((x) => x.toLowerCase() == q.toLowerCase());
    items.insert(0, q);
    if (items.length > max) items.removeRange(max, items.length);
    _save();
  }

  /// Xóa hết. Hàm đồng bộ (trả về void) để gọi được trong setState.
  static void clear() {
    items.clear();
    _save();
  }

  static Future<void> _save() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_prefsKey, items);
    } catch (_) {
      // lưu lỗi thì bỏ qua, lần sau lưu lại
    }
  }
}
