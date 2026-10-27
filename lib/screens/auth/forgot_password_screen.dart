import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/form_widgets.dart';

/// Module A (Trinh) – Quên mật khẩu
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_email.text.contains('@')) {
      setState(() => _error = 'Email chưa đúng định dạng');
      return;
    }
    // TODO(Trinh): gọi AuthService.sendPasswordReset(email)
    showAppToast(context, 'Đã gửi hướng dẫn đặt lại mật khẩu qua email');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Quên mật khẩu',
      children: [
        const Text('Nhập email đã đăng ký, chúng tôi sẽ gửi đường dẫn đặt lại mật khẩu.', style: AppStyles.muted),
        const SizedBox(height: 16),
        AppTextField(label: 'Email', hint: 'ten@email.com', controller: _email, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress, errorText: _error),
        const SizedBox(height: 18),
        ElevatedButton(onPressed: _send, child: const Text('Gửi hướng dẫn')),
      ],
    );
  }
}