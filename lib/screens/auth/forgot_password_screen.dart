import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/form_widgets.dart';

/// Module A (Trinh) – Quên mật khẩu: Firebase gửi link đặt lại vào email.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _id = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final id = _id.text.trim();
    if (id.isEmpty) {
      setState(() => _error = 'Nhập email hoặc số điện thoại');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthService().sendPasswordReset(id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        // Tra số điện thoại không ra thì server trả 404
        _error = (e is ApiException && e.status == 404) ? 'Không tìm thấy tài khoản với thông tin này' : AuthService.messageFor(e);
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
        const Text('Nhập email hoặc số điện thoại đã đăng ký, chúng tôi sẽ gửi đường dẫn đặt lại mật khẩu vào email của bạn.', style: AppStyles.muted),
        const SizedBox(height: 16),
        AppTextField(label: 'Email hoặc số điện thoại', hint: 'ten@email.com hoặc 0901234567', controller: _id, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress, errorText: _error),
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