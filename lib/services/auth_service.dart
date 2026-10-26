import 'package:firebase_auth/firebase_auth.dart';

import 'api_client.dart';
import 'user_service.dart';

/// Đăng ký, đăng nhập, đăng xuất, mật khẩu.
/// Đăng nhập dùng Firebase Auth; hồ sơ lưu qua API backend.
class AuthService {
  final _auth = FirebaseAuth.instance;

  /// Báo mỗi khi đăng nhập / đăng xuất (null = chưa đăng nhập).
  Stream<User?> authChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Khách tự đăng ký: tạo tài khoản rồi tạo hồ sơ qua API.
  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await UserService().createMe(name: name.trim(), phone: phone.trim());
  }

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Đổi mật khẩu: phải nhập đúng mật khẩu hiện tại.
  Future<void> changePassword(String current, String newPassword) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }
    final cred =
        EmailAuthProvider.credential(email: user.email!, password: current);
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
        case 'email-already-in-use':
          return 'Email này đã có tài khoản.';
        case 'weak-password':
          return 'Mật khẩu cần từ 6 ký tự.';
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'Email hoặc mật khẩu không đúng.';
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
