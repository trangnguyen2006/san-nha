import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../orders/admin_order_detail_screen.dart';
import 'admin_booking_labels.dart';
import 'booking_actions.dart';

/// Module D (Công) – Thẻ đơn bên Admin (Trang chủ admin, Đơn đặt).
/// Đơn chờ duyệt có nút Duyệt / Từ chối ngay trên thẻ.
class AdminBookingCard extends StatefulWidget {
  const AdminBookingCard({super.key, required this.booking});
  final Booking booking;

  @override
  State<AdminBookingCard> createState() => _AdminBookingCardState();
}

class _AdminBookingCardState extends State<AdminBookingCard> {
  bool _busy = false;

  Future<void> _act(Future<Booking?> Function(BuildContext, Booking) action) async {
    setState(() => _busy = true);
    await action(context, widget.booking);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final who = b.isCourt ? '${b.userName} · Sân ${b.court ?? ''}' : b.userName;
    final title = (b.isCourt ? b.venueName : b.tournamentName) ?? '';

    return AppCard(
      radius: 14,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrderDetailScreen(booking: b))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(kindTextOf(b), style: const TextStyle(fontSize: 11.5, color: AppColors.muted))),
              if (!b.isCancelled) ...[AdminPaymentBadge(booking: b), const SizedBox(width: 6)],
              BookingStatusBadge(booking: b),
            ],
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          MetaLine(icon: Icons.person_outline, text: who),
          if (b.isCourt) MetaLine(icon: Icons.schedule, text: scheduleTextOf(b)),
          MetaLine(icon: Icons.tag, text: b.code),
          if (b.isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: SmallButton(label: 'Từ chối', danger: true, onPressed: _busy ? null : () => _act(rejectBooking))),
                const SizedBox(width: 8),
                Expanded(child: SmallButton(label: 'Duyệt', onPressed: _busy ? null : () => _act(approveBooking))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
