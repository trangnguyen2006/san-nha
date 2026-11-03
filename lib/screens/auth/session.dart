import 'package:firebase_auth/firebase_auth.dart';

import '../../mock/mock_data.dart';
import '../../models/app_user.dart';
import '../../services/push_service.dart';
import '../../services/user_service.dart';

/// Module A (Trinh) – Hồ sơ của người đang đăng nhập.
/// Sau khi đăng nhập, chép hồ sơ thật sang MockData để các màn chưa nối API
/// (Trang chủ, đặt sân, hoạt động...) vẫn biết ai đang dùng app.
class Session {
  Session._();

  /// Hồ sơ thật lấy từ server. null = chưa đăng nhập hoặc chưa có hồ sơ.
  static AppUser? me;

  /// Gọi 1 lần khi mở app (trong main.dart, trước runApp).
  /// Luôn đăng xuất -> mỗi lần mở app đều vào Trang chủ khách ở trạng thái chưa đăng nhập.
  static Future<void> startup() async {
    if (FirebaseAuth.instance.currentUser != null) {
      // PUSH: xóa token khi còn đăng nhập, để máy thôi nhận thông báo của tài khoản này
      await PushService.instance.unregister();
      await FirebaseAuth.instance.signOut();
    }
    clear();
  }

  /// Gọi sau khi đăng nhập / đăng ký thành công.
  static Future<AppUser?> load() async {
    final u = await UserService().getMe();
    me = u;
    _syncMock(u);
    return u;
  }

  /// Gọi khi đăng xuất.
  static void clear() {
    me = null;
    MockData.isLoggedIn = false;
  }

  static void _syncMock(AppUser? u) {
    if (u == null) {
      MockData.isLoggedIn = false;
      return;
    }
    if (u.isAdmin) {
      MockData.admin
        ..name = u.name
        ..phone = u.phone
        ..email = u.email;
      MockData.isLoggedIn = false; // admin không dùng app khách
      return;
    }
    // Dùng lại đúng người dùng giả cũ (cùng email) để không mất đơn giả
    // khi đăng xuất rồi đăng nhập lại trong lúc app còn chạy.
    final existing = MockData.findCustomer(u.email);
    if (existing != null) {
      existing
        ..name = u.name
        ..phone = u.phone;
      MockData.user = existing;
    } else {
      final created = MockUser(name: u.name, phone: u.phone, email: u.email);
      MockData.customers.add(created);
      MockData.user = created;
    }
    MockData.isLoggedIn = true;
  }
}