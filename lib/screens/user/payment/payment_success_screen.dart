import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/booking.dart';
import '../../../widgets/badges.dart';
import '../activity/my_activity_screen.dart';
import 'order_draft.dart';

/// Module C (Bảo) – Gửi yêu cầu thành công, chờ duyệt.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final title = b.isApproved
        ? (b.isCourt ? 'Đơn đã được duyệt' : 'Đăng ký đã được xác nhận')
        : (b.isTransfer ? 'Đã gửi yêu cầu thanh toán' : (b.isCourt ? 'Đặt lịch thành công' : 'Đăng ký thành công'));
    final text = b.isApproved
        ? 'Bạn có thể xem lại biên lai trong Hoạt động của tôi.'
        : b.isTransfer
            ? 'Chủ sân sẽ đối soát số tiền theo mã ${b.code} rồi duyệt đơn. Bạn sẽ nhận thông báo khi đơn được duyệt.'
            : (b.isCourt
                ? 'Đơn đang chờ chủ sân duyệt. Bạn sẽ nhận thông báo ngay khi đơn được duyệt.'
                : 'Đăng ký đang chờ ban tổ chức xác nhận. Bạn sẽ nhận thông báo khi được xác nhận.');

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 24),
          children: [
            const Center(child: StatusCircle(kind: BadgeKind.ok, icon: Icons.check_circle_outline)),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: AppStyles.title),
            const SizedBox(height: 8),
            Center(child: BookingStatusBadge(booking: b)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: AppStyles.muted),
            const SizedBox(height: 16),
            OrderSummary.booking(b),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => MyActivityScreen(initialType: b.isCourt ? OrderType.court : OrderType.tournament)),
              ),
              child: const Text('Xem hoạt động của tôi'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }
}
