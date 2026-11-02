import '../core/dates.dart';

/// Trạng thái hiển thị của một giải.
enum TournamentStatus { open, closed, full, past }

extension TournamentStatusLabel on TournamentStatus {
  String get label => switch (this) {
        TournamentStatus.open => 'Đang mở đăng ký',
        TournamentStatus.closed => 'Đã đóng đăng ký',
        TournamentStatus.full => 'Hết suất',
        TournamentStatus.past => 'Đã diễn ra',
      };
}

/// Một giải đấu.
class Tournament {
  final String id;
  final String name;
  final String sport; // cl | pb | bd | tn
  final String venueId;
  final String date; // 'YYYY-MM-DD' ngày thi đấu
  final String deadline; // 'YYYY-MM-DD' hạn đăng ký
  final String prize;
  final int fee; // lệ phí / đội
  final int slots; // tổng số suất
  final int left; // số suất còn lại
  final String format;
  final TournamentStatus status; // server tính sẵn

  const Tournament({
    required this.id,
    required this.name,
    required this.sport,
    required this.venueId,
    required this.date,
    required this.deadline,
    required this.prize,
    required this.fee,
    required this.slots,
    required this.left,
    required this.format,
    required this.status,
  });

  bool get canRegister => status == TournamentStatus.open;

  /// Admin chỉ sửa được giải khi chưa hết hạn đăng ký (hết suất vẫn sửa được).
  bool get canEdit =>
      status == TournamentStatus.open || status == TournamentStatus.full;

  /// Số đội đang giữ suất (đơn bị từ chối, hủy đã được trả suất).
  int get registered => slots - left;

  /// Ngày hiển thị dạng dd/MM/yyyy.
  String get dateText => showDay(date);
  String get deadlineText => showDay(deadline);

  factory Tournament.fromJson(Map<String, dynamic> d) => Tournament(
        id: d['id'] ?? '',
        name: d['name'] ?? '',
        sport: d['sport'] ?? '',
        venueId: d['venueId'] ?? '',
        date: d['date'] ?? '',
        deadline: d['deadline'] ?? '',
        prize: d['prize'] ?? '',
        fee: (d['fee'] as num?)?.toInt() ?? 0,
        slots: (d['slots'] as num?)?.toInt() ?? 0,
        left: (d['left'] as num?)?.toInt() ?? 0,
        format: d['format'] ?? '',
        status: TournamentStatus.values.firstWhere(
          (s) => s.name == d['status'],
          orElse: () => TournamentStatus.open,
        ),
      );
}
