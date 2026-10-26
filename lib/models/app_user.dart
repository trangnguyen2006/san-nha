/// Một người dùng (khách hoặc admin).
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

  factory AppUser.fromJson(Map<String, dynamic> d) => AppUser(
        uid: d['uid'] ?? '',
        name: d['name'] ?? '',
        phone: d['phone'] ?? '',
        email: d['email'] ?? '',
        role: d['role'] ?? 'customer',
      );
}
