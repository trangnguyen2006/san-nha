import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';

/// Chưa đăng nhập -> guest; khách -> customer; admin -> admin.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.guest,
    required this.customer,
    required this.admin,
  });

  final Widget guest;
  final Widget customer;
  final Widget admin;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snap.data;
        if (user == null) return guest;
        // Đổi tài khoản -> key đổi -> hỏi lại vai trò
        return _RoleGate(
          key: ValueKey(user.uid),
          customer: customer,
          admin: admin,
        );
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  const _RoleGate({super.key, required this.customer, required this.admin});

  final Widget customer;
  final Widget admin;

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  late final Future<AppUser?> _me = UserService().getMe();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _me,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const _Loading();
        }
        final me = snap.data;
        if (me != null && me.isAdmin) return widget.admin;
        return widget.customer;
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
