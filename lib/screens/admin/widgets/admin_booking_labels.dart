import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../services/tournament_service.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/badges.dart';

// ---------------------------------------------------------------------------
// Module D (Công) – Nhãn và chữ hiển thị cho đơn bên admin (dùng model Booking).
// ---------------------------------------------------------------------------

BadgeKind kindOfBooking(Booking b) => b.isPending
    ? BadgeKind.wait
    : b.isApproved
        ? BadgeKind.ok
        : BadgeKind.no;

IconData iconOfBooking(Booking b) => b.isPending
    ? Icons.schedule
    : b.isApproved
        ? Icons.check_circle_outline
        : Icons.block;

String statusTextOf(Booking b) => b.isCancelled
    ? 'Đã hủy' // gồm cả bị từ chối; lý do ghi ở Chi tiết đơn
    : (b.statusLabel.isNotEmpty ? b.statusLabel : (b.isPending ? 'Chờ duyệt' : 'Đã duyệt'));

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) => AppBadge(text: statusTextOf(booking), kind: kindOfBooking(booking));
}

/// Nhãn tiền bên admin: Đã nhận tiền / Lệch số tiền / Chưa nhận tiền.
/// Khác PaymentBadge dùng chung ở chỗ có thêm "Lệch số tiền" sau khi đối soát.
/// Đơn thanh toán trực tiếp thì không hiện gì.
class AdminPaymentBadge extends StatelessWidget {
  const AdminPaymentBadge({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    if (!booking.isTransfer) return const SizedBox.shrink();
    return switch (booking.paymentStatus) {
      'received' => const AppBadge(text: 'Đã nhận tiền', kind: BadgeKind.ok),
      'mismatch' => const AppBadge(text: 'Lệch số tiền', kind: BadgeKind.no),
      _ => const AppBadge(text: 'Chưa nhận tiền', kind: BadgeKind.muted),
    };
  }
}

/// Đơn chuyển khoản đang chờ duyệt vì chưa nhận đủ tiền (gồm cả lệch tiền).
/// Luồng: nhận tiền rồi mới duyệt, nên đơn đã duyệt / đã hủy không tính.
bool isUnpaidTransfer(Booking b) => b.isTransfer && b.isPending && !b.isPaid;

/// "Đặt sân · Vãng lai" / "Giải đấu"
String kindTextOf(Booking b) => b.isCourt ? 'Đặt sân · ${b.mode == 'cd' ? 'Cố định' : 'Vãng lai'}' : 'Giải đấu';

/// "18:00 – 20:00" từ danh sách giờ bắt đầu [18, 19]
String hoursText(Booking b) => timeRangesText([for (final h in b.hours) h * 60], sep: ' – ');

/// "T3, T5"
String weekdaysText(Booking b) => [for (final w in [...b.weekdays]..sort()) kWeekdayShort[(w - 1).clamp(0, 6)]].join(', ');

String _day(String? key) {
  final d = key == null ? null : DateTime.tryParse(key);
  return d == null ? '' : formatDate(d);
}

/// Dòng lịch ngắn gọn trên thẻ đơn.
String scheduleTextOf(Booking b) {
  if (!b.isCourt) return b.tournamentName ?? '';
  if (b.mode == 'cd') return '${_day(b.start)} → ${_day(b.end)} · ${weekdaysText(b)} · ${hoursText(b)}';
  return '${_day(b.start)} · ${hoursText(b)}';
}

String createdTextOf(Booking b) {
  final c = b.createdAt;
  return c == null ? '' : '${formatDate(c)} ${formatHourMinute(c)}';
}

/// Tra môn (cl | pb | bd | tn) của đơn: Booking không lưu môn nên lấy qua sân / giải.
class SportLookup {
  SportLookup(this._venue, this._tour);
  final Map<String, String> _venue;
  final Map<String, String> _tour;

  static const empty = SportLookup._empty();
  const SportLookup._empty()
      : _venue = const {},
        _tour = const {};

  String? of(Booking b) => b.isCourt ? _venue[b.venueId] : _tour[b.tournamentId];

  static Future<SportLookup> load() async {
    final venues = VenueService().getAll();
    final tours = TournamentService().getAll();
    return SportLookup(
      {for (final v in await venues) v.id: v.sport},
      {for (final t in await tours) t.id: t.sport},
    );
  }
}

/// Hàng chip lọc môn theo mã môn (null = Tất cả).
class SportCodeChips extends StatelessWidget {
  const SportCodeChips({super.key, required this.selected, required this.onChanged, required this.count, this.padding = const EdgeInsets.fromLTRB(16, 10, 16, 4)});

  final String? selected;
  final ValueChanged<String?> onChanged;
  final int Function(String? sport) count;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final codes = <String?>[null, ...sportNames.keys];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (int i = 0; i < codes.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _chip(codes[i]),
          ],
        ],
      ),
    );
  }

  Widget _chip(String? code) {
    final on = code == selected;
    return Material(
      color: on ? AppColors.darkGreen : Colors.white,
      shape: StadiumBorder(side: BorderSide(color: on ? AppColors.darkGreen : AppColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => onChanged(code),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (code != null) ...[SportDot(color: AppColors.sport[code] ?? AppColors.muted), const SizedBox(width: 6)],
              Text(
                '${code == null ? 'Tất cả' : sportNames[code]} (${count(code)})',
                style: TextStyle(fontSize: 12, color: on ? Colors.white : AppColors.text, fontWeight: on ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
