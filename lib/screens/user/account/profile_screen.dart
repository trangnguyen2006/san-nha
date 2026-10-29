import 'package:flutter/material.dart';

import '../../../mock/mock_data.dart';
import '../../../services/api_client.dart';
import '../../../services/user_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../auth/session.dart';

/// Module A (Trinh) – Thông tin cơ bản (khách và admin dùng chung).
/// Lưu tên, số điện thoại thật lên server; email chỉ xem, không đổi được.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.user, this.emailHelper});

  /// Người dùng đang hiển thị (khách hoặc admin), dùng làm giá trị ban đầu.
  final MockUser user;

  /// Dòng ghi chú dưới ô email (màn admin truyền câu riêng).
  final String? emailHelper;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Ưu tiên hồ sơ thật từ server, chưa có thì dùng dữ liệu truyền vào
  late final _name = TextEditingController(text: Session.me?.name ?? widget.user.name);
  late final _phone = TextEditingController(text: Session.me?.phone ?? widget.user.phone);
  late final String _email = Session.me?.email ?? widget.user.email;
  final Map<String, String> _err = {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// Đưa mọi kiểu gõ về dạng 0901234567
  String _normalizePhone(String raw) {
    var p = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (p.startsWith('84') && p.length == 11) {
      p = '0${p.substring(2)}';
    } else if (p.length == 9 && !p.startsWith('0')) {
      p = '0$p';
    }
    return p;
  }

  Future<void> _save() async {
    _err.clear();
    final name = _name.text.trim();
    final phone = _normalizePhone(_phone.text);
    if (name.isEmpty) _err['name'] = 'Họ tên không được trống';
    if (!RegExp(r'^0\d{9}$').hasMatch(phone)) _err['phone'] = 'Số điện thoại gồm 10 số, bắt đầu bằng 0';
    setState(() {});
    if (_err.isNotEmpty) return;

    setState(() => _saving = true);
    try {
      await UserService().updateMe(name: name, phone: phone);
      // Tải lại hồ sơ thật -> cập nhật MockData để các màn khác hiện tên mới
      try {
        await Session.load();
      } catch (_) {}
      widget.user
        ..name = name
        ..phone = phone;
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : 'Không lưu được, vui lòng thử lại.';
      setState(() {
        _saving = false;
        if (msg.contains('điện thoại')) {
          _err['phone'] = msg;
        } else if (msg.contains('tên')) {
          _err['name'] = msg;
        } else {
          _err['form'] = msg;
        }
      });
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showAppToast(context, 'Đã lưu thông tin');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SubPageAppBar(title: 'Thông tin cơ bản'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppTextField(label: 'Họ và tên', hint: 'Nhập họ và tên', controller: _name, prefixIcon: Icons.person_outline, errorText: _err['name']),
          const SizedBox(height: 14),
          AppTextField(label: 'Số điện thoại', hint: '0901 234 567', controller: _phone, prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone, errorText: _err['phone']),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Email',
            initialValue: _email,
            prefixIcon: Icons.mail_outline,
            readOnly: true,
            helper: widget.emailHelper ?? 'Email dùng để đăng nhập, không đổi được.',
          ),
          if (_err['form'] != null) ...[
            const SizedBox(height: 14),
            NoteBox(kind: NoteKind.bad, text: _err['form']!),
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Lưu thay đổi'),
          ),
        ],
      ),
    );
  }
}