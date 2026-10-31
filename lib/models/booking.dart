/// Một đơn (đặt sân hoặc đăng ký giải).
class Booking {
  final String id;
  final String code; // SNxxxxxxx, cũng là nội dung chuyển khoản
  final String type; // court | tournament
  final String userId;
  final String userName;
  final String userPhone;
  final String status; // pending | approved | cancelled
  final String statusLabel; // Chờ duyệt | Đã duyệt | Đã hủy
  final String? cancelType; // rejected | cancelled | expired
  final String pay; // ck | tt
  final String paymentStatus; // unpaid | received | mismatch (chỉ đơn chuyển khoản)
  final int total;
  final DateTime? createdAt;

  // Có khi đối soát sao kê khớp tiền
  final int? paidAmount; // số tiền đã nhận
  final String? paymentRef; // mã giao dịch trên sao kê
  final DateTime? paidAt; final DateTime? decidedAt; // lúc ghi nhận đã nhận tiền

  // Chỉ có ở đơn đặt sân
  final String? venueId;
  final String? venueName;
  final int? court;
  final String? mode; // vl (vãng lai) | cd (cố định)
  final String? start; // 'YYYY-MM-DD'
  final String? end; // 'YYYY-MM-DD'
  final List<int> weekdays; // 1 = T2 ... 7 = CN
  final List<int> hours; // giờ bắt đầu mỗi khung, 18 = 18:00 – 19:00
  final int sessions; // số buổi

  // Chỉ có ở đơn đăng ký giải
  final String? tournamentId;
  final String? tournamentName;

  const Booking({
    required this.id,
    required this.code,
    required this.type,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.status,
    required this.statusLabel,
    required this.cancelType,
    required this.pay,
    required this.paymentStatus,
    required this.total,
    required this.createdAt,
    this.paidAmount,
    this.paymentRef,
    this.paidAt, this.decidedAt,
    this.venueId,
    this.venueName,
    this.court,
    this.mode,
    this.start,
    this.end,
    this.weekdays = const [],
    this.hours = const [],
    this.sessions = 0,
    this.tournamentId,
    this.tournamentName,
  });

  bool get isCourt => type == 'court';
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isCancelled => status == 'cancelled';

  /// Đơn chuyển khoản (mới có trạng thái tiền).
  bool get isTransfer => pay == 'ck';

  /// Đơn chuyển khoản đã được đối soát là nhận đủ tiền.
  bool get isPaid => isTransfer && paymentStatus == 'received';

  String get payLabel => isTransfer ? 'Chuyển khoản' : 'Thanh toán trực tiếp';

  /// Đối soát thấy khách chuyển lệch số tiền (thiếu hoặc thừa).
  bool get isPaymentMismatch => isTransfer && paymentStatus == 'mismatch';

  /// Nhãn trạng thái tiền; đơn trực tiếp trả về null.
  String? get paymentLabel => !isTransfer
      ? null
      : isPaid
      ? 'Đã nhận tiền'
      : isPaymentMismatch
      ? 'Lệch số tiền'
      : 'Chưa nhận tiền';

  /// Hủy tự động vì quá 5 phút chưa chuyển khoản.
  bool get isExpired => cancelType == 'expired';

  String get cancelReason => switch (cancelType) {
    'rejected' => 'Bị từ chối',
    'expired' => 'Hết hạn giữ chỗ',
    _ => 'Bị hủy sau khi đã duyệt',
  };

  static List<int> _ints(dynamic v) =>
      List<int>.from((v ?? const []).map((e) => (e as num).toInt()));

  /// Nhận cả chuỗi ISO lẫn Timestamp Firestore dạng {_seconds, _nanoseconds}.
  static DateTime? _date(dynamic v) {
    if (v is String) return DateTime.tryParse(v)?.toLocal();
    if (v is Map && v['_seconds'] is num) {
      return DateTime.fromMillisecondsSinceEpoch(
        (v['_seconds'] as num).toInt() * 1000,
      ).toLocal();
    }
    return null;
  }

  factory Booking.fromJson(Map<String, dynamic> d) => Booking(
    id: d['id'] ?? '',
    code: d['code'] ?? '',
    type: d['type'] ?? 'court',
    userId: d['userId'] ?? '',
    userName: d['userName'] ?? '',
    userPhone: d['userPhone'] ?? '',
    status: d['status'] ?? 'pending',
    statusLabel: d['statusLabel'] ?? '',
    cancelType: d['cancelType'],
    pay: d['pay'] ?? 'tt',
    paymentStatus: d['paymentStatus'] ?? 'unpaid',
    total: (d['total'] as num?)?.toInt() ?? 0,
    createdAt: _date(d['createdAt']),
    paidAmount: (d['paidAmount'] as num?)?.toInt(),
    paymentRef: d['paymentRef'],
    paidAt: _date(d['paidAt']), decidedAt: _date(d['decidedAt']),
    venueId: d['venueId'],
    venueName: d['venueName'],
    court: (d['court'] as num?)?.toInt(),
    mode: d['mode'],
    start: d['start'],
    end: d['end'],
    weekdays: _ints(d['wds']),
    hours: _ints(d['slots']),
    sessions: (d['sessions'] as num?)?.toInt() ?? 0,
    tournamentId: d['tournamentId'],
    tournamentName: d['tournamentName'],
  );
}
