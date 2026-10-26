import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/booking_rules.dart';
import '../core/dates.dart';
import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/tournament.dart';
import '../models/venue.dart';

/// Lỗi nghiệp vụ, message là câu tiếng Việt hiện thẳng cho người dùng.
class BookingException implements Exception {
  final String message;
  BookingException(this.message);
  @override
  String toString() => message;
}

class BookingService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _locks =>
      _db.collection('slotLocks');
  CollectionReference<Map<String, dynamic>> get _tournaments =>
      _db.collection('tournaments');

  static String _newCode() => 'SN${1000000 + Random().nextInt(9000000)}';

  static String _lockId(String venueId, int court, DateTime day, int hour) =>
      '${venueId}_${court}_${dayKey(day)}_$hour';

  /// Khóa dùng với watchTaken: ô (sân con, giờ) đã bị giữ chưa.
  static String takenKey(int court, int hour) => '${court}_$hour';

  static int _newestFirst(Booking a, Booking b) =>
      (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now());

  // ================= KHÁCH =================

  /// Hoạt động của tôi: mọi đơn của một khách, mới nhất trước.
  Stream<List<Booking>> watchMine(String uid) => _bookings
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((s) => s.docs.map(Booking.fromDoc).toList()..sort(_newestFirst));

  /// Màn Chọn lịch: các ô đã có người giữ trong một ngày của một sân.
  /// Dùng: taken.contains(BookingService.takenKey(court, hour)).
  Stream<Set<String>> watchTaken(String venueId, DateTime day) => _locks
      .where('venueId', isEqualTo: venueId)
      .where('date', isEqualTo: dayKey(day))
      .snapshots()
      .map((s) => s.docs.map((d) => takenKey(d['court'], d['hour'])).toSet());

  /// Tính trước tổng tiền để hiện trên màn Biên lai thanh toán.
  int estimateTotal({
    required Venue venue,
    required String mode,
    required DateTime start,
    List<int> weekdays = const [],
    required int hourCount,
  }) {
    final days = mode == 'cd' ? sessionsOf(start, weekdays) : [start];
    return days.fold<int>(
      0,
      (sum, d) => sum + priceFor(venue, d, fixed: mode == 'cd') * hourCount,
    );
  }

  /// Đặt sân. Trả về id đơn. Lỗi nghiệp vụ ném ra BookingException.
  Future<String> createCourtBooking({
    required Venue venue,
    required AppUser user,
    required String mode, // vl | cd
    required DateTime start,
    List<int> weekdays = const [],
    required int court,
    required List<int> hours,
    required String pay, // ck | tt
  }) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day0 = DateTime(start.year, start.month, start.day);

    if (!venue.accepting) {
      throw BookingException('Sân đang tạm ngưng nhận khách.');
    }
    if (mode != 'vl' && mode != 'cd') {
      throw BookingException('Hình thức đặt không hợp lệ.');
    }
    if (pay != 'ck' && pay != 'tt') {
      throw BookingException('Hình thức thanh toán không hợp lệ.');
    }
    if (court < 1 || court > venue.courts) {
      throw BookingException('Sân con không hợp lệ.');
    }
    if (hours.isEmpty) {
      throw BookingException('Hãy chọn ít nhất một khung giờ.');
    }
    if (hours.any((h) => h < openHour || h >= closeHour)) {
      throw BookingException('Chỉ đặt được trong khung 05:00 – 22:00.');
    }
    if (day0.isBefore(today)) {
      throw BookingException('Không đặt được ngày đã qua.');
    }
    if (mode == 'vl' && day0 == today && hours.any((h) => h <= now.hour)) {
      throw BookingException('Có khung giờ đã qua, hãy chọn lại.');
    }

    final sortedHours = [...hours]..sort();
    final sortedDays = [...weekdays]..sort();
    final List<DateTime> days;
    if (mode == 'vl') {
      days = [day0];
    } else {
      if (sortedDays.isEmpty) {
        throw BookingException('Hãy chọn thứ trong tuần cho gói cố định.');
      }
      days = sessionsOf(day0, sortedDays);
      if (days.length < minFixedSessions) {
        throw BookingException(
          'Gói cố định cần ít nhất $minFixedSessions buổi, hiện mới có '
          '${days.length} buổi. Hãy chọn thêm thứ trong tuần.',
        );
      }
    }

    final cells = [
      for (final d in days)
        for (final h in sortedHours) (day: d, hour: h),
    ];
    if (cells.length > 200) {
      throw BookingException('Đơn quá lớn, hãy chọn ít khung giờ hơn.');
    }
    final lockIds = [
      for (final c in cells) _lockId(venue.id, court, c.day, c.hour),
    ];

    final total = estimateTotal(
      venue: venue,
      mode: mode,
      start: day0,
      weekdays: sortedDays,
      hourCount: sortedHours.length,
    );

    final ref = _bookings.doc();
    final data = <String, dynamic>{
      'code': _newCode(),
      'type': 'court',
      'userId': user.uid,
      'userName': user.name,
      'userPhone': user.phone,
      'status': 'pending',
      'cancelType': null,
      'pay': pay,
      'paymentStatus': 'unpaid',
      'total': total,
      'createdAt': FieldValue.serverTimestamp(),
      'venueId': venue.id,
      'court': court,
      'mode': mode,
      'start': dayKey(day0),
      'end': dayKey(mode == 'vl' ? day0 : endOfPackage(day0)),
      'wds': mode == 'cd' ? sortedDays : <int>[],
      'slots': sortedHours,
      'sessions': days.length,
      'lockIds': lockIds,
    };

    await _db.runTransaction((tx) async {
      // 1. Đọc hết các phiếu giữ chỗ trước (transaction bắt buộc đọc trước, ghi sau).
      for (var i = 0; i < cells.length; i++) {
        final snap = await tx.get(_locks.doc(lockIds[i]));
        if (snap.exists) {
          final c = cells[i];
          throw BookingException(
            'Sân $court ngày ${showDay(dayKey(c.day))} lúc '
            '${c.hour.toString().padLeft(2, '0')}:00 đã có người đặt.',
          );
        }
      }
      // 2. Tạo đơn và toàn bộ phiếu giữ chỗ cùng lúc.
      tx.set(ref, data);
      for (var i = 0; i < cells.length; i++) {
        tx.set(_locks.doc(lockIds[i]), {
          'venueId': venue.id,
          'court': court,
          'date': dayKey(cells[i].day),
          'hour': cells[i].hour,
          'bookingId': ref.id,
          'userId': user.uid,
        });
      }
    });
    return ref.id;
  }

  /// Đăng ký giải: trừ 1 suất và tạo đơn trong cùng một transaction.
  Future<String> registerTournament({
    required String tournamentId,
    required AppUser user,
    required String pay, // ck | tt
  }) async {
    if (pay != 'ck' && pay != 'tt') {
      throw BookingException('Hình thức thanh toán không hợp lệ.');
    }
    final tRef = _tournaments.doc(tournamentId);
    final ref = _bookings.doc();

    await _db.runTransaction((tx) async {
      final snap = await tx.get(tRef);
      if (!snap.exists) throw BookingException('Không tìm thấy giải.');
      final t = Tournament.fromDoc(snap);
      final status = t.statusOn(DateTime.now());
      if (status != TournamentStatus.open) {
        throw BookingException('Giải ${status.label.toLowerCase()}.');
      }
      tx.update(tRef, {'left': t.left - 1});
      tx.set(ref, {
        'code': _newCode(),
        'type': 'tournament',
        'userId': user.uid,
        'userName': user.name,
        'userPhone': user.phone,
        'status': 'pending',
        'cancelType': null,
        'pay': pay,
        'paymentStatus': 'unpaid',
        'total': t.fee,
        'createdAt': FieldValue.serverTimestamp(),
        'tournamentId': tournamentId,
        'lockIds': <String>[],
      });
    });
    return ref.id;
  }

  // ================= ADMIN =================

  /// Mọi đơn, mới nhất trước. Lọc theo trạng thái / loại ngay trên màn hình.
  Stream<List<Booking>> watchAll() => _bookings
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Booking.fromDoc).toList());

  Stream<Booking> watchOne(String id) =>
      _bookings.doc(id).snapshots().map(Booking.fromDoc);

  Future<void> approve(Booking b) async {
    if (!b.isPending) throw BookingException('Chỉ duyệt được đơn đang chờ.');
    await _bookings.doc(b.id).update({'status': 'approved'});
  }

  /// Từ chối đơn đang chờ: mở lại khung giờ / trả lại suất.
  Future<void> reject(Booking b) async {
    if (!b.isPending) throw BookingException('Chỉ từ chối được đơn đang chờ.');
    await _cancel(b, 'rejected');
  }

  /// Hủy đơn đã duyệt: mở lại khung giờ / trả lại suất. Không hoàn tiền tự động.
  Future<void> cancelApproved(Booking b) async {
    if (!b.isApproved) throw BookingException('Chỉ hủy được đơn đã duyệt.');
    await _cancel(b, 'cancelled');
  }

  Future<void> _cancel(Booking b, String cancelType) async {
    // Bước 1: đổi trạng thái đơn (+ trả suất nếu là đơn giải).
    final first = _db.batch();
    first.update(_bookings.doc(b.id), {
      'status': 'cancelled',
      'cancelType': cancelType,
    });
    if (!b.isCourt && b.tournamentId != null) {
      first.update(_tournaments.doc(b.tournamentId), {
        'left': FieldValue.increment(1),
      });
    }
    await first.commit();

    // Bước 2: xóa phiếu giữ chỗ theo từng nhóm 15 (giới hạn của Security Rules).
    for (var i = 0; i < b.lockIds.length; i += 15) {
      final batch = _db.batch();
      for (final id in b.lockIds.skip(i).take(15)) {
        batch.delete(_locks.doc(id));
      }
      await batch.commit();
    }
  }
}
