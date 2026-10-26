import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/user/venue_list_page.dart';
import 'services/auth_service.dart';
import 'widgets/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sân Nhà',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // TODO: thay 3 màn tạm bằng màn thật khi ráp giao diện
      home: AuthGate(
        guest: const VenueListPage(), // chưa đăng nhập: Trang chủ khách
        customer: const VenueListPage(), // khách đã đăng nhập: Trang chủ khách
        admin: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => AuthService().signOut(),
              child: const Text('Đây là màn admin – Đăng xuất'),
            ),
          ),
        ),
      ),
    );
  }
}
