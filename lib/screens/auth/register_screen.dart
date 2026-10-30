import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import 'session.dart';

/// Module A (Trinh) – Đăng ký (không có OTP).
/// Đăng ký xong KHÔNG tự đăng nhập: chuyển thẳng sang màn Đăng nhập.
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
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_phone, _email, _name, _pass, _pass2]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Đưa mọi kiểu gõ về dạng 0901234567 (ô có sẵn +84 nên khách hay gõ thiếu số 0).
  String _normalizePhone(String raw) {
    var p = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('84') && p.length == 11) {
      p = '0${p.substring(2)}';
    } else if (p.length == 9 && !p.startsWith('0')) {
      p = '0$p';
    }
    return p;
  }

  Future<void> _submit() async {
    _err.clear();
    final phone = _normalizePhone(_phone.text);
    final email = _email.text.trim();
    final name = _name.text.trim();

    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) _err['phone'] = 'Số điện thoại gồm 10 số, bắt đầu bằng 0';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) _err['email'] = 'Email chưa đúng định dạng';
    if (name.isEmpty) _err['name'] = 'Nhập họ và tên';
    if (_pass.text.length < 6) _err['pass'] = 'Mật khẩu từ 6 ký tự';
    if (_pass2.text != _pass.text) _err['pass2'] = 'Mật khẩu nhập lại chưa khớp';
    setState(() {});
    if (_err.isNotEmpty) return;

    setState(() => _loading = true);
    try {
      // Tạo tài khoản Firebase + tạo hồ sơ trên server (lỗi thì tự xóa tài khoản vừa tạo)
      await AuthService().register(name: name, phone: phone, email: email, password: _pass.text);
      // Firebase tự đăng nhập khi tạo tài khoản -> đăng xuất ngay để khách tự đăng nhập lại
      await AuthService().signOut();
      Session.clear();
    } catch (e) {
      if (!mounted) return;
      final msg = AuthService.messageFor(e);
      setState(() {
        _loading = false;
        if (msg.contains('Email') || msg.contains('email')) {
          _err['email'] = msg;
        } else if (msg.contains('điện thoại')) {
          _err['phone'] = msg;
        } else {
          _err['form'] = msg;
        }
      });
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    // Thay màn Đăng ký bằng màn Đăng nhập (bấm quay lại không về lại form đăng ký)
    Navigator.pushReplacementNamed(context, AppRoutes.login);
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
        AppTextField(label: 'Số điện thoại của bạn (*)', hint: 'Nhập số điện thoại', controller: _phone, keyboardType: TextInputType.phone, prefix: phonePrefix, errorText: _err['phone']),
        const SizedBox(height: 14),
        AppTextField(label: 'Email của bạn (*)', hint: 'Nhập email của bạn', controller: _email, keyboardType: TextInputType.emailAddress, errorText: _err['email']),
        const SizedBox(height: 14),
        AppTextField(label: 'Tên đầy đủ (*)', hint: 'Nhập họ và tên', controller: _name, errorText: _err['name']),
        const SizedBox(height: 14),
        AppTextField(label: 'Mật khẩu (*)', hint: 'Nhập mật khẩu', controller: _pass, obscure: true, errorText: _err['pass']),
        const SizedBox(height: 14),
        AppTextField(label: 'Nhập lại mật khẩu (*)', hint: 'Nhập lại mật khẩu', controller: _pass2, obscure: true, errorText: _err['pass2']),
        if (_err['form'] != null) ...[
          const SizedBox(height: 12),
          NoteBox(kind: NoteKind.bad, text: _err['form']!),
        ],
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Đăng ký'),
        ),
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