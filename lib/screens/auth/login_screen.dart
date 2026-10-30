import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import 'saved_login.dart';
import 'session.dart';

/// Module A (Trinh) – Đăng nhập khách (email hoặc số điện thoại).
/// Tài khoản admin không được đăng nhập ở đây, phải qua trang quản trị.
/// Có ô "Lưu phiên đăng nhập": lần sau tự điền sẵn tài khoản + mật khẩu.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.popOnSuccess = false});

  /// true = mở từ requireLogin(), đăng nhập xong quay lại màn trước
  final bool popOnSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _id = TextEditingController();
  final _pass = TextEditingController();
  bool _remember = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  /// Có tài khoản đã lưu thì điền sẵn và tick sẵn ô "Lưu phiên đăng nhập"
  Future<void> _loadSaved() async {
    final saved = await SavedLogin.read(SavedLogin.customer);
    if (saved == null || !mounted) return;
    setState(() {
      _id.text = saved.id;
      _pass.text = saved.password;
      _remember = true;
    });
  }

  @override
  void dispose() {
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final id = _id.text.trim();
    if (id.isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Nhập email/số điện thoại và mật khẩu');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().signIn(id, _pass.text);
      final me = await Session.load();
      if (me != null && me.isAdmin) {
        // Tài khoản admin -> không cho vào app khách
        await AuthService().signOut();
        Session.clear();
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = 'Đây là tài khoản quản trị, hãy đăng nhập ở trang quản trị.';
        });
        return;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AuthService.messageFor(e);
      });
      return;
    }

    // Đăng nhập thành công: lưu hoặc xóa tài khoản đã nhớ theo ô tick
    if (_remember) {
      await SavedLogin.save(SavedLogin.customer, id, _pass.text);
    } else {
      await SavedLogin.clear(SavedLogin.customer);
    }

    if (!mounted) return;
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
        AppTextField(label: 'Email hoặc số điện thoại', hint: 'Nhập email hoặc số điện thoại', controller: _id, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 14),
        AppTextField(label: 'Mật khẩu', hint: 'Nhập mật khẩu', controller: _pass, prefixIcon: Icons.lock_outline, obscure: true, errorText: _error),
        Row(
          children: [
            Checkbox(value: _remember, activeColor: AppColors.darkGreen, onChanged: (v) => setState(() => _remember = v ?? false)),
            const Text('Lưu phiên đăng nhập', style: TextStyle(fontSize: 12)),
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