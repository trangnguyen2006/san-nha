import 'package:flutter/material.dart';

import '../../mock/mock_data.dart';
import '../../widgets/app_dialogs.dart';
import 'login_screen.dart';

/// Chặn chức năng cần đăng nhập. Nếu chưa đăng nhập: mở màn Đăng nhập,
/// đăng nhập xong thì QUAY LẠI đúng màn đang đứng và trả về true.
///
///   if (!await requireLogin(context)) return;
///   // ...làm tiếp việc cần đăng nhập
Future<bool> requireLogin(BuildContext context) async {
  if (MockData.isLoggedIn) return true; // TODO(Trinh): đổi thành AuthService.isLoggedIn
  showAppToast(context, 'Vui lòng đăng nhập để tiếp tục');
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const LoginScreen(popOnSuccess: true)),
  );
  return ok == true;
}