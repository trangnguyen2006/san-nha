import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';

/// Module A (Trinh) – Đăng nhập. Gọi AuthService khi có API.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.popOnSuccess = false});

  /// true = mở từ requireLogin(), đăng nhập xong quay lại màn trước
  final bool popOnSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _remember = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Nhập email/số điện thoại và mật khẩu');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    // TODO(Trinh): thay bằng await AuthService.login(...) và bắt lỗi e.message
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    if (!MockData.checkUserLogin(_email.text, _pass.text)) {
      setState(() {
        _loading = false;
        _error = 'Email/số điện thoại hoặc mật khẩu không đúng';
      });
      return;
    }
    MockData.isLoggedIn = true;
    setState(() => _loading = false);
    showAppToast(context, 'Đăng nhập thành công');
    if (widget.popOnSuccess) {
      Navigator.pop(context, true);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userShell, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Đăng nhập',
      children: [
        const Center(child: LogoBox()),
        const SizedBox(height: 8),
        const Center(child: Text('Sân Nhà', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.darkGreen))),
        const Center(child: Text('Tìm sân, đặt lịch, chơi ngay', style: AppStyles.muted)),
        const SizedBox(height: 20),
        AppTextField(label: 'Email hoặc số điện thoại', hint: 'Nhập email hoặc số điện thoại', controller: _email, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 14),
        AppTextField(label: 'Mật khẩu', hint: 'Nhập mật khẩu', controller: _pass, prefixIcon: Icons.lock_outline, obscure: true, errorText: _error),
        const SizedBox(height: 8),
        const NoteBox(text: 'Tài khoản demo: nguyenvana@email.com (hoặc 0901 234 567), mật khẩu 123456'),
        Row(
          children: [
            Checkbox(value: _remember, activeColor: AppColors.darkGreen, onChanged: (v) => setState(() => _remember = v ?? false)),
            const Text('Lưu mật khẩu', style: TextStyle(fontSize: 12)),
            const Spacer(),
            TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.forgotPassword), child: const Text('Quên mật khẩu?')),
          ],
        ),
        const SizedBox(height: 4),
        ElevatedButton(
          onPressed: _loading ? null : _login,
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Đăng nhập'),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Chưa có tài khoản?', style: AppStyles.muted),
            TextButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.register), child: const Text('Đăng ký')),
          ],
        ),
        const Divider(color: AppColors.border),
        Center(
          child: TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.adminLogin),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: const Text('Bạn là chủ sân? Đăng nhập trang quản trị'),
          ),
        ),
      ],
    );
  }
}