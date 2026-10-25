import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/dates.dart';
import '../models/tournament.dart';

class TournamentService {
  final _col = FirebaseFirestore.instance.collection('tournaments');

  /// Admin: tất cả giải, xếp theo ngày thi đấu.
  Stream<List<Tournament>> watchAll() => _col
      .orderBy('date')
      .snapshots()
      .map((s) => s.docs.map(Tournament.fromDoc).toList());

  /// Khách: chỉ giải chưa diễn ra, xếp theo ngày thi đấu.
  Stream<List<Tournament>> watchUpcoming() => _col
      .where('date', isGreaterThanOrEqualTo: dayKey(DateTime.now()))
      .orderBy('date')
      .snapshots()
      .map((s) => s.docs.map(Tournament.fromDoc).toList());

  Stream<Tournament> watchOne(String id) =>
      _col.doc(id).snapshots().map(Tournament.fromDoc);

  /// Admin: tạo giải mới. Trả về id giải.
  Future<String> create({
    required String name,
    required String sport,
    required String venueId,
    required DateTime date,
    required DateTime deadline,
    required String prize,
    required int fee,
    required int slots,
    required String format,
  }) async {
    if (!deadline.isBefore(date)) {
      throw ArgumentError('Hạn đăng ký phải trước ngày thi đấu.');
    }
    if (slots <= 0) {
      throw ArgumentError('Số suất phải lớn hơn 0.');
    }
    final ref = await _col.add({
      'name': name.trim(),
      'sport': sport,
      'venueId': venueId,
      'date': dayKey(date),
      'deadline': dayKey(deadline),
      'prize': prize.trim(),
      'fee': fee,
      'slots': slots,
      'left': slots, // giải mới: còn đủ suất
      'format': format.trim(),
    });
    return ref.id;
  }
}
