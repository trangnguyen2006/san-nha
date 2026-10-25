import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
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

  static final _auth = AuthService();
  static final _users = UserService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = authSnap.data;
        if (user == null) return guest;

        return StreamBuilder<AppUser?>(
          stream: _users.watch(user.uid),
          builder: (context, userSnap) {
            if (userSnap.connectionState == ConnectionState.waiting) {
              return const _Loading();
            }
            final me = userSnap.data;
            if (me != null && me.isAdmin) return admin;
            return customer;
          },
        );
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
