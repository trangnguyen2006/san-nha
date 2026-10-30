import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/form_widgets.dart';

/// Module A (Trinh) – Quên mật khẩu (khách và admin dùng chung):
/// nhập email, Firebase gửi link đặt lại vào email đó.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = 'Email chưa đúng định dạng');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().sendPasswordReset(email);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AuthService.messageFor(e);
      });
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    showAppToast(context, 'Đã gửi link đặt lại mật khẩu. Kiểm tra cả hộp thư rác.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Quên mật khẩu',
      children: [
        const Text('Nhập email đã đăng ký, chúng tôi sẽ gửi đường dẫn đặt lại mật khẩu vào email của bạn.', style: AppStyles.muted),
        const SizedBox(height: 16),
        AppTextField(label: 'Email', hint: 'Nhập mail của bạn', controller: _email, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress, errorText: _error),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _loading ? null : _send,
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Gửi hướng dẫn'),
        ),
      ],
    );
  }
}