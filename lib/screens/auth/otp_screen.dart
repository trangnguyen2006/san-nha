import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/badges.dart';

/// Module A (Trinh) – Xác nhận OTP
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone, required this.email, required this.name, required this.password});
  final String phone;
  final String email;
  final String name;
  final String password;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _ctrls = List.generate(6, (_) => TextEditingController());
  final _nodes = List.generate(6, (_) => FocusNode());
  Timer? _timer;
  int _left = 59;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _left = 59;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _ctrls) {
      c.dispose();
    }
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _confirm() {
    final code = _ctrls.map((c) => c.text).join();
    if (code.length < 6) {
      showAppToast(context, 'Nhập đủ 6 số');
      return;
    }
    // TODO(Trinh): gọi AuthService.verifyOtp(...)
    // Dữ liệu giả: mã OTP nào đủ 6 số cũng được, tạo tài khoản mới để đăng nhập.
    MockData.registerCustomer(name: widget.name, phone: widget.phone, email: widget.email, password: widget.password);
    showAppToast(context, 'Đăng ký thành công. Mời bạn đăng nhập.');
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Xác nhận OTP',
      children: [
        const SizedBox(height: 8),
        const Center(child: StatusCircle(kind: BadgeKind.ok, icon: Icons.phone_android)),
        const SizedBox(height: 16),
        const Center(child: Text('Nhập mã xác nhận', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        const SizedBox(height: 4),
        Text('Mã gồm 6 số đã được gửi tới ${widget.phone}.', textAlign: TextAlign.center, style: AppStyles.muted),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < 6; i++)
              Container(
                width: 44,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: TextField(
                  controller: _ctrls[i],
                  focusNode: _nodes[i],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
                  ),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 5) _nodes[i + 1].requestFocus();
                    if (v.isEmpty && i > 0) _nodes[i - 1].requestFocus();
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: _left > 0
              ? Text.rich(TextSpan(style: AppStyles.muted, children: [
                  const TextSpan(text: 'Gửi lại mã sau '),
                  TextSpan(text: '${_left ~/ 60}:${two(_left % 60)}', style: AppStyles.price),
                ]))
              : TextButton(
                  onPressed: () {
                    _start();
                    showAppToast(context, 'Đã gửi lại mã OTP');
                  },
                  child: const Text('Gửi lại mã'),
                ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _confirm, child: const Text('Xác nhận')),
      ],
    );
  }
}