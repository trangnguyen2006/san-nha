import 'package:flutter/material.dart';

import '../../../mock/mock_data.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';

/// Module A (Trinh) – Thông tin cơ bản. Admin cũng dùng lại màn này.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user, this.emailHelper = 'Dùng để gửi biên lai và thông báo lịch.'});
  final MockUser user;
  final String emailHelper;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _email = TextEditingController(text: widget.user.email);
  final Map<String, String> _err = {};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    _err.clear();
    if (_name.text.trim().isEmpty) _err['name'] = 'Nhập họ tên';
    if (_phone.text.trim().length < 9) _err['phone'] = 'Số điện thoại chưa đúng';
    if (!_email.text.contains('@')) _err['email'] = 'Email chưa đúng định dạng';
    setState(() {});
    if (_err.isNotEmpty) return;
    // TODO(Trinh): gọi UserService.updateProfile(...)
    widget.user
      ..name = _name.text.trim()
      ..phone = _phone.text.trim()
      ..email = _email.text.trim();
    showAppToast(context, 'Đã lưu thay đổi');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Thông tin cơ bản'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Họ tên', controller: _name, errorText: _err['name']),
          const SizedBox(height: 14),
          AppTextField(label: 'Số điện thoại', controller: _phone, keyboardType: TextInputType.phone, errorText: _err['phone']),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            helper: widget.emailHelper,
            errorText: _err['email'],
          ),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: _save, child: const Text('Lưu thay đổi')),
        ],
      ),
    );
  }
}