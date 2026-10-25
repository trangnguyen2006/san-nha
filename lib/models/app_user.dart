import 'package:cloud_firestore/cloud_firestore.dart';

/// Một người dùng trong collection `users` (khách hoặc admin).
class AppUser {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role; // customer | admin

  const AppUser({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      name: d['name'] ?? '',
      phone: d['phone'] ?? '',
      email: d['email'] ?? '',
      role: d['role'] ?? 'customer',
    );
  }
}
