import 'package:flutter/material.dart';

import '../models/booking.dart';
import 'badges.dart';

/// Nhãn trạng thái tiền của đơn, dùng chung cho app khách (C) và admin (D).
/// Chuyển khoản: "Đã nhận tiền" (xanh), "Lệch số tiền" (vàng) hoặc "Chưa nhận tiền" (xám).
/// Thanh toán trực tiếp: không hiện gì.
///
///   PaymentBadge(booking: b)
class PaymentBadge extends StatelessWidget {
  const PaymentBadge({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final label = booking.paymentLabel;
    if (label == null) return const SizedBox.shrink();
    return AppBadge(
      text: label,
      kind: booking.isPaid
          ? BadgeKind.ok
          : (booking.isPaymentMismatch ? BadgeKind.wait : BadgeKind.muted),
    );
  }
}
