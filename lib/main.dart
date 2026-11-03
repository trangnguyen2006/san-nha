import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/app_routes.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/session.dart';
import 'screens/user/user_shell.dart';
import 'services/push_service.dart'; // PUSH
import 'widgets/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Màn hình chờ (logo có chữ) hiện trong lúc khởi động, ít nhất 1 giây để kịp nhìn thấy
  runApp(const _SplashApp());
  await Future.wait([
    () async {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      // Mở app: khách giữ đăng nhập, admin bị đăng xuất -> luôn mở ở Trang chủ khách.
      await Session.startup();
    }(),
    Future.delayed(const Duration(seconds: 1)),
  ]);
  // PUSH: bật thông báo đẩy. Không await để hộp thoại xin quyền không chặn màn hình chờ.
  PushService.instance.start();
  runApp(const MyApp());
}

/// Màn hình chờ: logo Sân Nhà đầy đủ (có chữ) giữa nền trắng.
class _SplashApp extends StatelessWidget {
  const _SplashApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          // Ảnh có lề trắng rộng (hình chỉ ~44% khung) nên phóng 1,4 lần bề ngang màn hình:
          // lề trắng tràn ra ngoài (trùng nền), logo chiếm ~62% bề ngang
          child: FractionallySizedBox(widthFactor: 1.4, child: Image.asset('assets/logo.png')),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sân Nhà',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // PUSH: để hiện thông báo khi app đang mở
      scaffoldMessengerKey: PushService.messengerKey,
      // Cuộn tới đầu / cuối danh sách không kéo dãn nội dung (áp dụng cả app)
      scrollBehavior: const _NoStretchScrollBehavior(),
      // AuthGate (của Trang) chọn màn theo tài khoản Firebase.
      // UI mẫu: khách -> UserShell (4 tab), admin -> AdminShell (5 tab).
      home: AuthGate(
        guest: const UserShell(), // chưa đăng nhập: app khách
        customer: const UserShell(), // khách đã đăng nhập: app khách
        admin: const AdminShell(), // tài khoản admin: app quản trị
      ),
      // Các màn gốc khác (đăng nhập, đăng ký, admin...) – xem core/app_routes.dart
      routes: AppRoutes.routes,
    );
  }
}

/// Tắt hiệu ứng kéo dãn / vệt sáng khi cuộn quá đầu hoặc cuối danh sách.
/// Kéo xuống để tải lại (RefreshIndicator) vẫn hoạt động bình thường.
class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}