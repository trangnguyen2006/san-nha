import 'package:cloud_firestore/cloud_firestore.dart';

/// Một đơn trong collection `bookings` (đặt sân hoặc đăng ký giải).
class Booking {
  final String id;
  final String code; // SNxxxxxxx, cũng là nội dung chuyển khoản
  final String type; // court | tournament
  final String userId;
  final String userName;
  final String userPhone;
  final String status; // pending | approved | cancelled
  final String? cancelType; // rejected | cancelled
  final String pay; // ck | tt
  final String paymentStatus; // unpaid | received | mismatch
  final int total;
  final DateTime? createdAt;

  // Chỉ có ở đơn đặt sân
  final String? venueId;
  final int? court;
  final String? mode; // vl (vãng lai) | cd (cố định)
  final String? start; // 'YYYY-MM-DD'
  final String? end; // 'YYYY-MM-DD'
  final List<int> weekdays; // 1 = T2 ... 7 = CN
  final List<int> hours; // giờ bắt đầu mỗi khung, ví dụ 18 = 18:00 – 19:00
  final int sessions; // số buổi
  final List<String> lockIds;

  // Chỉ có ở đơn đăng ký giải
  final String? tournamentId;

  const Booking({
    required this.id,
    required this.code,
    required this.type,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.status,
    required this.cancelType,
    required this.pay,
    required this.paymentStatus,
    required this.total,
    required this.createdAt,
    this.venueId,
    this.court,
    this.mode,
    this.start,
    this.end,
    this.weekdays = const [],
    this.hours = const [],
    this.sessions = 0,
    this.lockIds = const [],
    this.tournamentId,
  });

  bool get isCourt => type == 'court';
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isCancelled => status == 'cancelled';

  String get statusLabel => switch (status) {
    'pending' => 'Chờ duyệt',
    'approved' => 'Đã duyệt',
    _ => 'Đã hủy',
  };

  String get payLabel => pay == 'ck' ? 'Chuyển khoản' : 'Thanh toán trực tiếp';

  String get cancelReason =>
      cancelType == 'rejected' ? 'Bị từ chối' : 'Bị hủy sau khi đã duyệt';

  static List<int> _ints(dynamic v) =>
      List<int>.from((v ?? const []).map((e) => (e as num).toInt()));

  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Booking(
      id: doc.id,
      code: d['code'] ?? '',
      type: d['type'] ?? 'court',
      userId: d['userId'] ?? '',
      userName: d['userName'] ?? '',
      userPhone: d['userPhone'] ?? '',
      status: d['status'] ?? 'pending',
      cancelType: d['cancelType'],
      pay: d['pay'] ?? 'tt',
      paymentStatus: d['paymentStatus'] ?? 'unpaid',
      total: (d['total'] as num?)?.toInt() ?? 0,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      venueId: d['venueId'],
      court: (d['court'] as num?)?.toInt(),
      mode: d['mode'],
      start: d['start'],
      end: d['end'],
      weekdays: _ints(d['wds']),
      hours: _ints(d['slots']),
      sessions: (d['sessions'] as num?)?.toInt() ?? 0,
      lockIds: List<String>.from(d['lockIds'] ?? const []),
      tournamentId: d['tournamentId'],
    );
  }
}
