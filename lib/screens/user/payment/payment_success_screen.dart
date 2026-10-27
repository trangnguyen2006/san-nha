import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/order_summary_card.dart';
import '../activity/my_activity_screen.dart';

/// Module C (Bảo) – Gửi yêu cầu thành công, chờ duyệt.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.order});
  final MockOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final ok = o.status == OrderStatus.approved;
    final title = ok
        ? (o.isCourt ? 'Đơn đã được duyệt' : 'Đăng ký đã được xác nhận')
        : (o.payByTransfer ? 'Thanh toán thành công' : (o.isCourt ? 'Đặt lịch thành công' : 'Đăng ký thành công'));
    final text = ok
        ? 'Bạn có thể xem lại biên lai trong Hoạt động của tôi.'
        : (o.isCourt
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
            Center(child: StatusBadge(status: o.status)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: AppStyles.muted),
            const SizedBox(height: 16),
            OrderSummaryCard(order: o),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => MyActivityScreen(initialType: o.type)),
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