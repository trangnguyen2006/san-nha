import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../auth/session.dart';

/// Module A (Trinh) – Đăng nhập Admin. Không phải admin thì báo lỗi, không cho vào.
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _id = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  String? _error;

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
      // Sai mật khẩu hoặc không phải admin -> ném lỗi, tự đăng xuất
      await AuthService().signInAdmin(id, _pass.text);
      try {
        await Session.load();
      } catch (_) {}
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
                AppTextField(label: 'Email hoặc số điện thoại', hint: 'Nhập email hoặc số điện thoại', controller: _id, prefixIcon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 14),
                AppTextField(label: 'Mật khẩu', hint: 'Nhập mật khẩu', controller: _pass, prefixIcon: Icons.lock_outline, obscure: true, errorText: _error),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Đăng nhập'),
                ),
                const SizedBox(height: 10),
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