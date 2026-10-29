import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../mock/mock_data.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';

/// Module A (Trinh) – Đổi mật khẩu (khách và admin dùng chung).
/// Đổi thật trên Firebase: đổi xong chỉ đăng nhập được bằng mật khẩu mới.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.user});

  /// Giữ lại để màn admin truyền vào như cũ.
  /// Mật khẩu luôn đổi cho tài khoản Firebase đang đăng nhập.
  final MockUser? user;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _new2 = TextEditingController();
  final Map<String, String> _err = {};
  bool _loading = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _err.clear();
    if (_old.text.isEmpty) _err['old'] = 'Nhập mật khẩu hiện tại';
    if (_new.text.length < 6) {
      _err['new'] = 'Mật khẩu mới từ 6 ký tự';
    } else if (_new.text == _old.text) {
      _err['new'] = 'Mật khẩu mới phải khác mật khẩu hiện tại';
    }
    if (_new2.text != _new.text) _err['new2'] = 'Mật khẩu nhập lại chưa khớp';
    setState(() {});
    if (_err.isNotEmpty) return;

    setState(() => _loading = true);
    try {
      // Kiểm tra mật khẩu cũ với Firebase rồi đổi sang mật khẩu mới
      await AuthService().changePassword(_old.text, _new.text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        final wrongOld = e is FirebaseAuthException && (e.code == 'invalid-credential' || e.code == 'wrong-password');
        if (wrongOld) {
          _err['old'] = 'Mật khẩu hiện tại không đúng';
        } else {
          _err['new2'] = AuthService.messageFor(e);
        }
      });
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    showAppToast(context, 'Đổi mật khẩu thành công. Lần sau hãy đăng nhập bằng mật khẩu mới.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SubPageAppBar(title: 'Đổi mật khẩu'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Mật khẩu hiện tại', hint: 'Nhập mật khẩu hiện tại', controller: _old, prefixIcon: Icons.lock_outline, obscure: true, errorText: _err['old']),
          const SizedBox(height: 14),
          AppTextField(label: 'Mật khẩu mới', hint: 'Ít nhất 6 ký tự', controller: _new, prefixIcon: Icons.lock_reset, obscure: true, errorText: _err['new']),
          const SizedBox(height: 14),
          AppTextField(label: 'Nhập lại mật khẩu mới', hint: 'Nhập lại mật khẩu mới', controller: _new2, prefixIcon: Icons.lock_reset, obscure: true, errorText: _err['new2']),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Đổi mật khẩu'),
          ),
        ],
      ),
    );
  }
}