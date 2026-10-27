import 'package:flutter/material.dart';

import '../screens/admin/admin_login_screen.dart';
import '../screens/admin/admin_shell.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';

/// Tên các màn gốc. Màn con (chi tiết sân, đặt lịch...) mở bằng
/// Navigator.push(MaterialPageRoute(...)) ngay trong màn cha.
class AppRoutes {
  AppRoutes._();

  /// '/' là màn `home` trong main.dart (AuthGate -> UserShell / AdminShell),
  /// nên KHÔNG khai báo lại trong routes bên dưới.
  static const String userShell = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String adminLogin = '/admin/login';
  static const String adminShell = '/admin'; // app admin: 5 tab

  static Map<String, WidgetBuilder> get routes => {
        login: (_) => const LoginScreen(),
        register: (_) => const RegisterScreen(),
        forgotPassword: (_) => const ForgotPasswordScreen(),
        adminLogin: (_) => const AdminLoginScreen(),
        adminShell: (_) => const AdminShell(),
      };
}