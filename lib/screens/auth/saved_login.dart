import 'package:shared_preferences/shared_preferences.dart';

/// Module A (Trinh) – Nhớ tài khoản + mật khẩu khi tick "Lưu phiên đăng nhập".
/// Lưu bằng shared_preferences (thư viện có sẵn của nhóm). Khách và admin lưu riêng.
/// Lưu ý: mật khẩu lưu dạng chữ thường trên máy, chỉ nên dùng cho bản demo.
class SavedLogin {
  SavedLogin._();

  static const String customer = 'customer';
  static const String admin = 'admin';

  /// Đọc tài khoản đã lưu. null = chưa lưu gì.
  static Future<({String id, String password})?> read(String role) async {
    try {
      final p = await SharedPreferences.getInstance();
      final id = p.getString('saved_login_${role}_id');
      final pass = p.getString('saved_login_${role}_pass');
      if (id == null || pass == null) return null;
      return (id: id, password: pass);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(String role, String id, String password) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('saved_login_${role}_id', id);
      await p.setString('saved_login_${role}_pass', password);
    } catch (_) {}
  }

  static Future<void> clear(String role) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove('saved_login_${role}_id');
      await p.remove('saved_login_${role}_pass');
    } catch (_) {}
  }
}