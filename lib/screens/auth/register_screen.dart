import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/form_widgets.dart';
import 'otp_screen.dart';

/// Module A (Trinh) – Đăng ký
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final Map<String, String> _err = {};

  @override
  void dispose() {
    for (final c in [_phone, _email, _name, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    _err.clear();
    final phone = _phone.text.trim();
    final email = _email.text.trim();
    if (MockData.normalizePhone(phone).length < 9) {
      _err['phone'] = 'Số điện thoại chưa đúng';
    } else if (MockData.isPhoneTaken(phone)) {
      _err['phone'] = 'Số điện thoại này đã được đăng ký';
    }
    if (email.isNotEmpty && !email.contains('@')) {
      _err['email'] = 'Email chưa đúng định dạng';
    } else if (MockData.isEmailTaken(email)) {
      _err['email'] = 'Email này đã được đăng ký';
    }
    if (_name.text.trim().isEmpty) _err['name'] = 'Nhập họ và tên';
    if (_pass.text.length < 6) _err['pass'] = 'Mật khẩu từ 6 ký tự';
    if (_pass2.text != _pass.text) _err['pass2'] = 'Mật khẩu nhập lại chưa khớp';
    setState(() {});
    if (_err.isNotEmpty) return;
    // TODO(Trinh): gọi AuthService.register(...)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpScreen(phone: phone, email: email, name: _name.text.trim(), password: _pass.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phonePrefix = Container(
      padding: const EdgeInsets.only(left: 12, right: 8),
      margin: const EdgeInsets.only(right: 8),
      decoration: const BoxDecoration(border: Border(right: BorderSide(color: AppColors.border))),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag, size: 16, color: Color(0xFFDA251D)),
          SizedBox(width: 4),
          Text('+84', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
    return AuthScaffold(
      title: 'Đăng ký',
      children: [
        AppTextField(label: 'Số điện thoại của bạn', hint: 'Nhập số điện thoại', controller: _phone, keyboardType: TextInputType.phone, prefix: phonePrefix, errorText: _err['phone']),
        const SizedBox(height: 14),
        AppTextField(label: 'Email của bạn', hint: 'Nhập email của bạn', controller: _email, keyboardType: TextInputType.emailAddress, errorText: _err['email']),
        const SizedBox(height: 14),
        AppTextField(label: 'Tên đầy đủ (*)', hint: 'Nhập họ và tên', controller: _name, errorText: _err['name']),
        const SizedBox(height: 14),
        AppTextField(label: 'Mật khẩu (*)', hint: 'Nhập mật khẩu', controller: _pass, obscure: true, errorText: _err['pass']),
        const SizedBox(height: 14),
        AppTextField(label: 'Nhập lại mật khẩu', hint: 'Nhập lại mật khẩu', controller: _pass2, obscure: true, errorText: _err['pass2']),
        const SizedBox(height: 18),
        ElevatedButton(onPressed: _submit, child: const Text('Đăng ký')),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Bạn đã có tài khoản?', style: AppStyles.muted),
            TextButton(onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login), child: const Text('Đăng nhập')),
          ],
        ),
      ],
    );
  }
}