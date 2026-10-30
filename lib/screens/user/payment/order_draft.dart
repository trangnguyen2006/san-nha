import 'package:flutter/material.dart';

import '../../../core/dates.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/booking.dart';
import '../../../services/booking_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../auth/session.dart';

/// Module C (Bảo) – Đơn chưa gửi lên server (từ Chọn lịch hoặc Chi tiết giải).
/// Gửi đi bằng [submit] với cách thanh toán đã chọn, nhận lại Booking thật.
class OrderDraft {
  const OrderDraft.court({
    required MockVenue this.venue,
    required this.fixed,
    required this.start,
    this.weekdays = const [],
    required this.court,
    required this.hours,
    required this.total,
    this.sessions = 1,
    this.end,
  }) : tournament = null;

  OrderDraft.tournament(MockTournament this.tournament)
      : venue = null,
        fixed = false,
        start = tournament.date,
        weekdays = const [],
        court = 0,
        hours = const [],
        total = tournament.fee,
        sessions = 0,
        end = null;

  /// Màn Chi tiết giải (Module B) còn truyền MockOrder: chỉ lấy giải ra.
  factory OrderDraft.fromMock(MockOrder o) => OrderDraft.tournament(o.tournament!);

  final MockVenue? venue;
  final MockTournament? tournament;
  final bool fixed;
  final DateTime start;
  final List<int> weekdays; // 1 = T2 ... 7 = CN (theo API)
  final int court;
  final List<int> hours; // giờ bắt đầu, 18 = 18:00 – 19:00
  final int total; // server tính (quote)
  final int sessions;
  final DateTime? end;

  bool get isCourt => venue != null;
  String get title => isCourt ? venue!.name : tournament!.name;
  Sport get sport => isCourt ? venue!.sport : tournament!.sport;

  Future<Booking> submit({required bool transfer}) {
    final pay = transfer ? 'ck' : 'tt';
    final service = BookingService();
    if (!isCourt) {
      return service.registerTournament(tournamentId: tournament!.id, pay: pay);
    }
    return service.createCourtBooking(
      venueId: venue!.id,
      mode: fixed ? 'cd' : 'vl',
      start: start,
      weekdays: weekdays,
      court: court,
      hours: hours,
      pay: pay,
    );
  }
}

// ------------------------------------------------------------ chữ hiển thị

/// [1, 3] -> "T2, T4"
String weekdaysText(List<int> wds) =>
    [for (final w in [...wds]..sort()) kWeekdayShort[(w - 1).clamp(0, 6)]].join(', ');

/// [18, 19] -> "18:00–20:00"
String hoursText(List<int> hours) => timeRangesText([for (final h in hours) h * 60]);

String _day(String? key) => key == null ? '' : showDay(key);

/// Dòng lịch ngắn của một đơn đặt sân.
String scheduleOf(Booking b) {
  if (!b.isCourt) return b.tournamentName ?? '';
  final date = b.mode == 'cd' ? '${_day(b.start)} – ${_day(b.end)}' : _day(b.start);
  return 'Sân ${b.court ?? ''} · $date · ${hoursText(b.hours)}';
}

String createdTextOf(Booking b) {
  final c = b.createdAt;
  return c == null ? '' : '${formatDate(c)} ${formatHourMinute(c)}';
}

BadgeKind kindOfBooking(Booking b) =>
    b.isPending ? BadgeKind.wait : (b.isApproved ? BadgeKind.ok : BadgeKind.no);

IconData iconOfBooking(Booking b) =>
    b.isPending ? Icons.schedule : (b.isApproved ? Icons.check_circle_outline : Icons.block);

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) => AppBadge(
        text: booking.statusLabel.isNotEmpty ? booking.statusLabel : 'Chờ duyệt',
        kind: kindOfBooking(booking),
      );
}

// ------------------------------------------------------------ thẻ tóm tắt

/// Thẻ tóm tắt đơn (Biên lai thanh toán, Gửi yêu cầu, Biên lai).
/// Dựng từ đơn nháp [OrderSummary.draft] hoặc đơn thật [OrderSummary.booking].
class OrderSummary extends StatelessWidget {
  const OrderSummary._({required this.title, required this.subtitle, required this.rows, required this.total, this.sport});

  factory OrderSummary.draft(OrderDraft d) {
    final who = Session.me?.name ?? MockData.user.name;
    if (!d.isCourt) {
      final t = d.tournament!;
      return OrderSummary._(
        sport: d.sport,
        title: d.title,
        subtitle: 'Giải đấu ${d.sport.label.toLowerCase()}',
        total: d.total,
        rows: [
          ('Ngày thi đấu', formatDate(t.date)),
          ('Thể thức', t.format),
          ('Người đăng ký', who),
        ],
      );
    }
    return OrderSummary._(
      sport: d.sport,
      title: d.title,
      subtitle: 'Sân ${d.court} · ${d.fixed ? 'Cố định' : 'Vãng lai'}',
      total: d.total,
      rows: [
        ('Ngày', d.fixed && d.end != null ? '${formatDayMonth(d.start)} – ${formatDate(d.end!)}' : formatDate(d.start)),
        if (d.fixed) ('Thứ trong tuần', weekdaysText(d.weekdays)),
        if (d.fixed) ('Số buổi', '${d.sessions} buổi'),
        ('Giờ', hoursText(d.hours)),
        ('Người đặt', who),
      ],
    );
  }

  factory OrderSummary.booking(Booking b, {Sport? sport}) {
    if (!b.isCourt) {
      return OrderSummary._(
        sport: sport,
        title: b.tournamentName ?? 'Giải đấu',
        subtitle: 'Đăng ký giải đấu',
        total: b.total,
        rows: [('Người đăng ký', b.userName)],
      );
    }
    final fixed = b.mode == 'cd';
    return OrderSummary._(
      sport: sport,
      title: b.venueName ?? 'Sân',
      subtitle: 'Sân ${b.court ?? ''} · ${fixed ? 'Cố định' : 'Vãng lai'}',
      total: b.total,
      rows: [
        ('Ngày', fixed ? '${_day(b.start)} – ${_day(b.end)}' : _day(b.start)),
        if (fixed) ('Thứ trong tuần', weekdaysText(b.weekdays)),
        if (fixed) ('Số buổi', '${b.sessions} buổi'),
        ('Giờ', hoursText(b.hours)),
        ('Người đặt', b.userName),
      ],
    );
  }

  final Sport? sport;
  final String title;
  final String subtitle;
  final List<(String, String)> rows;
  final int total;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sport != null) ...[
                Padding(padding: const EdgeInsets.only(top: 2), child: SportTag(sport: sport!, short: true)),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 8),
          for (final r in rows) KeyValueRow(label: r.$1, value: r.$2),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, color: AppColors.border)),
          Row(
            children: [
              const Text('Tổng cộng', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(formatMoney(total), style: AppStyles.price.copyWith(fontSize: 17)),
            ],
          ),
        ],
      ),
    );
  }
}
