import '../core/dates.dart';
import '../models/booking.dart';
import 'api_client.dart';

/// Kết quả tính trước tiền.
class BookingQuote {
  final int total;
  final int sessions;
  final String start;
  final String end;
  const BookingQuote(this.total, this.sessions, this.start, this.end);
}

/// API đặt sân, đăng ký giải, duyệt đơn.
/// Lỗi nghiệp vụ (trùng lịch, hết suất...) ném ra ApiException có câu tiếng Việt.
class BookingService {
  final _api = ApiClient.instance;

  /// Khóa dùng với getTaken: ô (sân con, giờ) đã bị giữ chưa.
  static String takenKey(int court, int hour) => '${court}_$hour';

  // ================= KHÁCH =================

  /// Màn Chọn lịch: các ô đã bị giữ trong một ngày.
  /// Dùng: taken.contains(BookingService.takenKey(court, hour)).
  Future<Set<String>> getTaken(String venueId, DateTime day) async {
    final list = asList(
      await _api.get(
        '/bookings/taken',
        query: {'venueId': venueId, 'date': dayKey(day)},
      ),
    );
    return list
        .map(
          (e) =>
              takenKey((e['court'] as num).toInt(), (e['hour'] as num).toInt()),
        )
        .toSet();
  }

  Map<String, dynamic> _courtBody({
    required String venueId,
    required String mode,
    required DateTime start,
    required List<int> weekdays,
    required int court,
    required List<int> hours,
  }) => {
    'venueId': venueId,
    'mode': mode,
    'start': dayKey(start),
    'weekdays': weekdays,
    'court': court,
    'hours': hours,
  };

  /// Tính trước tổng tiền, số buổi (không lưu gì).
  Future<BookingQuote> quote({
    required String venueId,
    required String mode, // vl | cd
    required DateTime start,
    List<int> weekdays = const [], // 1 = T2 ... 7 = CN
    required int court,
    required List<int> hours,
  }) async {
    final d = asMap(
      await _api.post(
        '/bookings/quote',
        body: _courtBody(
          venueId: venueId,
          mode: mode,
          start: start,
          weekdays: weekdays,
          court: court,
          hours: hours,
        ),
      ),
    );
    return BookingQuote(
      (d['total'] as num).toInt(),
      (d['sessions'] as num).toInt(),
      d['start'],
      d['end'],
    );
  }

  /// Đặt sân.
  Future<Booking> createCourtBooking({
    required String venueId,
    required String mode, // vl | cd
    required DateTime start,
    List<int> weekdays = const [],
    required int court,
    required List<int> hours,
    required String pay, // ck | tt
  }) async => Booking.fromJson(
    asMap(
      await _api.post(
        '/bookings/court',
        auth: true,
        body: {
          ..._courtBody(
            venueId: venueId,
            mode: mode,
            start: start,
            weekdays: weekdays,
            court: court,
            hours: hours,
          ),
          'pay': pay,
        },
      ),
    ),
  );

  /// Đăng ký giải.
  Future<Booking> registerTournament({
    required String tournamentId,
    required String pay, // ck | tt
  }) async => Booking.fromJson(
    asMap(
      await _api.post(
        '/bookings/tournament',
        auth: true,
        body: {'tournamentId': tournamentId, 'pay': pay},
      ),
    ),
  );

  /// Hoạt động của tôi.
  Future<List<Booking>> getMine() async =>
      asList(await _api.get('/bookings/mine', auth: true))
          .map(Booking.fromJson)
          .toList();

  /// Chi tiết một đơn (chủ đơn hoặc admin).
  Future<Booking> getOne(String id) async =>
      Booking.fromJson(asMap(await _api.get('/bookings/$id', auth: true)));

  /// Khách báo đã chuyển khoản: server giữ chỗ tiếp, không tự hủy sau 5 phút.
  Future<Booking> claimPaid(String id) async => Booking.fromJson(
    asMap(await _api.patch('/bookings/$id/claim-paid', auth: true)),
  );

  // ================= ADMIN =================

  /// Mọi đơn. status: pending | approved | cancelled; type: court | tournament.
  Future<List<Booking>> getAll({String? status, String? type}) async => asList(
    await _api.get(
      '/bookings',
      auth: true,
      query: {'status': ?status, 'type': ?type},
    ),
  ).map(Booking.fromJson).toList();

  Future<Booking> approve(String id) async => Booking.fromJson(
    asMap(await _api.patch('/bookings/$id/approve', auth: true)),
  );

  /// Từ chối đơn đang chờ: mở lại khung giờ / trả suất.
  Future<Booking> reject(String id) async => Booking.fromJson(
    asMap(await _api.patch('/bookings/$id/reject', auth: true)),
  );

  /// Hủy đơn đã duyệt: mở lại khung giờ / trả suất.
  Future<Booking> cancel(String id) async => Booking.fromJson(
    asMap(await _api.patch('/bookings/$id/cancel', auth: true)),
  );

  /// Đánh dấu đơn chuyển khoản đã nhận đủ tiền (admin tự xác nhận).
  Future<Booking> markPaid(String id) async => Booking.fromJson(
    asMap(await _api.patch('/bookings/$id/paid', auth: true)),
  );
}
