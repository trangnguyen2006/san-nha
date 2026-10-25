import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/venue.dart';

/// Mọi thao tác với collection `venues` đi qua class này.
/// Màn hình chỉ gọi VenueService, không gọi Firestore trực tiếp.
class VenueService {
  final _col = FirebaseFirestore.instance.collection('venues');

  /// Danh sách sân, tự cập nhật khi dữ liệu trên Firestore thay đổi.
  Stream<List<Venue>> watchAll() => _col
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map(Venue.fromDoc).toList());

  /// Một sân theo id, tự cập nhật.
  Stream<Venue> watchOne(String id) =>
      _col.doc(id).snapshots().map(Venue.fromDoc);

  /// Admin: thêm mới hoặc lưu thay đổi một sân.
  Future<void> save(Venue venue) => _col.doc(venue.id).set(venue.toMap());

  /// Admin: bật / tắt nhận khách.
  Future<void> setAccepting(String id, bool accepting) =>
      _col.doc(id).update({'accepting': accepting});
}
