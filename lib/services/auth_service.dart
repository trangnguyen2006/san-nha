import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'api_client.dart';
import 'push_service.dart'; // PUSH
import 'user_service.dart';

/// Đăng ký, đăng nhập, đăng xuất, mật khẩu.
/// Đăng nhập dùng Firebase Auth; hồ sơ lưu qua API backend.
class AuthService {
  final _auth = FirebaseAuth.instance;

  /// Báo mỗi khi đăng nhập / đăng xuất (null = chưa đăng nhập).
  Stream<User?> authChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Gõ email thì dùng luôn, gõ số điện thoại thì tra ra email.
  Future<String> _emailFrom(String input) async {
    final s = input.trim();
    if (s.contains('@')) return s;
    return UserService().emailByPhone(s);
  }

  /// Khách tự đăng ký: tạo tài khoản rồi tạo hồ sơ qua API.
  /// Nếu tạo hồ sơ lỗi (vd. trùng số) thì xóa tài khoản vừa tạo để khách đăng ký lại được.
  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await UserService().createMe(name: name.trim(), phone: phone.trim());
    } on ApiException catch (e) {
      // Mất mạng / hết giờ chờ: có thể server đã tạo hồ sơ rồi -> hỏi lại trước khi xóa.
      if (e.status == 0 && await _hasProfile()) return;
      await _deleteQuietly(cred.user);
      rethrow;
    } catch (_) {
      await _deleteQuietly(cred.user);
      rethrow;
    }
  }

  Future<bool> _hasProfile() async {
    try {
      return await UserService().getMe() != null;
    } catch (_) {
      return false;
    }
  }

  /// Xóa tài khoản vừa tạo; lỗi khi xóa thì bỏ qua để giữ nguyên lỗi gốc.
  Future<void> _deleteQuietly(User? user) async {
    try {
      await user?.delete();
    } catch (_) {
      await _auth.signOut();
    }
  }

  /// [emailOrPhone] là email hoặc số điện thoại.
  Future<void> signIn(String emailOrPhone, String password) async {
    final email = await _emailFrom(emailOrPhone);
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Đăng nhập màn admin: không phải admin thì đăng xuất và báo lỗi.
  Future<void> signInAdmin(String emailOrPhone, String password) async {
    await signIn(emailOrPhone, password);
    final AppUser? me;
    try {
      me = await UserService().getMe();
    } catch (_) {
      // Chưa xác nhận được là admin -> không để đăng nhập dở dang
      await _auth.signOut();
      rethrow;
    }
    if (me == null || !me.isAdmin) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'not-admin');
    }
  }

  /// PUSH: xóa token thông báo khi còn đăng nhập, rồi mới đăng xuất.
  Future<void> signOut() async {
    await PushService.instance.unregister();
    await _auth.signOut();
  }

  Future<void> sendPasswordReset(String emailOrPhone) async {
    final email = await _emailFrom(emailOrPhone);
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Đổi mật khẩu: phải nhập đúng mật khẩu hiện tại.
  Future<void> changePassword(String current, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    final cred = EmailAuthProvider.credential(
      email: user.email!,
      password: current,
    );
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  /// Đổi mọi loại lỗi thành câu tiếng Việt để hiện cho người dùng.
  static String messageFor(Object e) {
    if (e is ApiException) return e.message;
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Email chưa đúng định dạng.';
        case 'not-admin':
          return 'Tài khoản này không có quyền quản trị.';
        case 'email-already-in-use':
          return 'Email này đã có tài khoản.';
        case 'weak-password':
          return 'Mật khẩu cần từ 6 ký tự.';
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Tài khoản hoặc mật khẩu không đúng.';
        case 'too-many-requests':
          return 'Thử sai quá nhiều lần, vui lòng đợi một lúc.';
        case 'network-request-failed':
          return 'Không có kết nối mạng.';
        case 'requires-recent-login':
          return 'Vui lòng đăng nhập lại rồi thử lại.';
      }
      return 'Lỗi tài khoản: ${e.code}';
    }
    return 'Đã có lỗi xảy ra, vui lòng thử lại.';
  }
}