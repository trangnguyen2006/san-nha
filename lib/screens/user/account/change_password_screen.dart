import 'package:flutter/material.dart';

import '../../../mock/mock_data.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';

/// Module A (Trinh) – Đổi mật khẩu. Admin cũng dùng lại màn này.
/// user = null -> đổi mật khẩu khách đang dùng app; Admin truyền MockData.admin.
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.user});
  final MockUser? user;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _cur = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final Map<String, String> _err = {};

  MockUser get _user => widget.user ?? MockData.user;

  @override
  void dispose() {
    _cur.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    _err.clear();
    if (_cur.text.isEmpty) {
      _err['cur'] = 'Nhập mật khẩu hiện tại';
    } else if (_cur.text != _user.password) {
      _err['cur'] = 'Mật khẩu hiện tại không đúng';
    }
    if (_new.text.length < 6) {
      _err['new'] = 'Mật khẩu mới từ 6 ký tự';
    } else if (_new.text == _cur.text) {
      _err['new'] = 'Mật khẩu mới phải khác mật khẩu hiện tại';
    }
    if (_confirm.text != _new.text) _err['confirm'] = 'Mật khẩu nhập lại chưa khớp';
    setState(() {});
    if (_err.isNotEmpty) return;
    // TODO(Trinh): gọi AuthService.changePassword(...)
    _user.password = _new.text; // từ giờ đăng nhập phải dùng mật khẩu mới
    showAppToast(context, 'Đã đổi mật khẩu. Lần sau đăng nhập bằng mật khẩu mới.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Đổi mật khẩu'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Mật khẩu hiện tại', controller: _cur, obscure: true, errorText: _err['cur']),
          const SizedBox(height: 14),
          AppTextField(label: 'Mật khẩu mới', controller: _new, obscure: true, helper: 'Tối thiểu 6 ký tự.', errorText: _err['new']),
          const SizedBox(height: 14),
          AppTextField(label: 'Nhập lại mật khẩu mới', controller: _confirm, obscure: true, errorText: _err['confirm']),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: _save, child: const Text('Đổi mật khẩu')),
        ],
      ),
    );
  }
}