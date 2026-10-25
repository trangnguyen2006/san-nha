import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserService {
  final _col = FirebaseFirestore.instance.collection('users');

  /// Thông tin một người dùng, tự cập nhật. null = chưa có hồ sơ.
  Stream<AppUser?> watch(String uid) => _col
      .doc(uid)
      .snapshots()
      .map((d) => d.exists ? AppUser.fromDoc(d) : null);

  Future<AppUser?> get(String uid) async {
    final d = await _col.doc(uid).get();
    return d.exists ? AppUser.fromDoc(d) : null;
  }

  /// Màn Thông tin cơ bản: sửa họ tên và số điện thoại.
  Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
  }) => _col.doc(uid).update({'name': name.trim(), 'phone': phone.trim()});
}
