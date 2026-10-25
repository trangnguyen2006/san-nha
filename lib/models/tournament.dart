import 'package:cloud_firestore/cloud_firestore.dart';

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

/// Một giải trong collection `tournaments`.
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
  final int left; // số suất còn lại (đã trừ đơn chờ duyệt + đã duyệt)
  final String format;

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
  });

  /// Trạng thái tính theo ngày hôm nay.
  TournamentStatus statusOn(DateTime now) {
    final today = dayKey(now);
    if (date.compareTo(today) < 0) return TournamentStatus.past;
    if (deadline.compareTo(today) < 0) return TournamentStatus.closed;
    if (left <= 0) return TournamentStatus.full;
    return TournamentStatus.open;
  }

  bool canRegister(DateTime now) => statusOn(now) == TournamentStatus.open;

  factory Tournament.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Tournament(
      id: doc.id,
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
    );
  }
}
