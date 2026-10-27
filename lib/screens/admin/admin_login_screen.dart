import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';

// Lưu tạm tài khoản admin khi tick "Lưu mật khẩu" (mất khi tắt app).
// TODO(Trang): khi nối AuthService có thể lưu bằng shared_preferences.
String? _savedId;
String? _savedPass;

/// Module D (Trang) – Đăng nhập Admin
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _phone = TextEditingController(text: _savedId ?? '');
  final _pass = TextEditingController(text: _savedPass ?? '');
  bool _remember = _savedId != null;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    if (_phone.text.trim().isEmpty || _pass.text.isEmpty) {
      setState(() => _error = 'Nhập email/số điện thoại và mật khẩu');
      return;
    }
    // TODO(Trang): AuthService.login + kiểm tra role admin
    if (!MockData.checkAdminLogin(_phone.text, _pass.text)) {
      setState(() => _error = 'Email/số điện thoại hoặc mật khẩu không đúng');
      return;
    }
    if (_remember) {
      _savedId = _phone.text.trim();
      _savedPass = _pass.text;
    } else {
      _savedId = null;
      _savedPass = null;
    }
    setState(() => _error = null);
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.adminShell, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          GreenHeader(
            padding: const EdgeInsets.fromLTRB(16, 40, 16, 28),
            child: Column(
              children: [
                if (Navigator.of(context).canPop())
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    ),
                  ),
                const LogoBox(size: 64),
                const SizedBox(height: 12),
                const Text('Sân Nhà Admin', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Quản lý cụm sân, đơn đặt và giải đấu', style: TextStyle(color: Colors.white.withAlpha(230), fontSize: 13)),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(label: 'Email hoặc số điện thoại', hint: 'Nhập email hoặc số điện thoại', controller: _phone, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 14),
                AppTextField(label: 'Mật khẩu', hint: 'Nhập mật khẩu', controller: _pass, prefixIcon: Icons.lock_outline, obscure: true, errorText: _error),
                Row(
                  children: [
                    Checkbox(value: _remember, activeColor: AppColors.darkGreen, onChanged: (v) => setState(() => _remember = v ?? false)),
                    const Text('Lưu mật khẩu', style: TextStyle(fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                ElevatedButton(onPressed: _login, child: const Text('Đăng nhập')),
                const SizedBox(height: 10),
                const NoteBox(text: 'Tài khoản demo: admin@sannha.vn (hoặc 0908 123 456), mật khẩu 123456'),
                TextButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userShell, (_) => false),
                  child: const Text('Về app khách hàng'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}