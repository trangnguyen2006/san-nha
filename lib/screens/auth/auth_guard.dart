import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../widgets/app_dialogs.dart';
import 'login_screen.dart';
import 'session.dart';

/// Chặn chức năng cần đăng nhập. Nếu chưa đăng nhập: mở màn Đăng nhập,
/// đăng nhập xong thì QUAY LẠI đúng màn đang đứng và trả về true.
///
///   if (!await requireLogin(context)) return;
///   // ...làm tiếp việc cần đăng nhập
Future<bool> requireLogin(BuildContext context) async {
  if (FirebaseAuth.instance.currentUser != null) {
    // Đã đăng nhập (vd. mở lại app) nhưng chưa tải hồ sơ -> tải luôn
    if (Session.me == null) {
      try {
        await Session.load();
      } catch (_) {}
    }
    return true;
  }
  showAppToast(context, 'Vui lòng đăng nhập để tiếp tục');
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const LoginScreen(popOnSuccess: true)),
  );
  return ok == true;
}