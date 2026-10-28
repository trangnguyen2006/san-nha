import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/booking.dart';
import 'cards.dart';
import 'payment_badge.dart';

/// Các dòng thông tin thanh toán trong chi tiết đơn.
/// Khách (C – Biên lai):         PaymentInfo(booking: b)
/// Admin (D – Chi tiết đơn):     PaymentInfo(booking: b, forAdmin: true)
///
/// Chỉ trả về các dòng, đặt bên trong AppCard của màn mình.
class PaymentInfo extends StatelessWidget {
  const PaymentInfo({super.key, required this.booking, this.forAdmin = false});

  final Booking booking;
  final bool forAdmin; // true: hiện thêm mã giao dịch và thời gian nhận

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final paidAt = b.paidAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyValueRow(label: 'Hình thức', value: b.payLabel),
        if (b.isTransfer)
          _WidgetRow(
            label: 'Thanh toán',
            child: PaymentBadge(booking: b),
          ),
        if (b.isPaid && b.paidAmount != null)
          KeyValueRow(label: 'Đã nhận', value: formatMoney(b.paidAmount!)),
        if (forAdmin && b.isPaid && b.paymentRef != null)
          KeyValueRow(label: 'Mã giao dịch', value: b.paymentRef!),
        if (forAdmin && b.isPaid && paidAt != null)
          KeyValueRow(
            label: 'Thời gian nhận',
            value: '${formatHourMinute(paidAt)} ${formatDate(paidAt)}',
          ),
      ],
    );
  }
}

/// Giống KeyValueRow nhưng bên phải là widget (nhãn màu).
class _WidgetRow extends StatelessWidget {
  const _WidgetRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}
