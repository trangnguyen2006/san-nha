import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/order_summary_card.dart';
import 'payment_success_screen.dart';
import 'qr_payment_screen.dart';

/// Module C (Bảo) – Biên lai thanh toán: xem lại đơn, chọn cách thanh toán.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.order});
  final MockOrder order;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _transfer = true;

  void _continue() {
    widget.order.payByTransfer = _transfer;
    if (_transfer) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => QrPaymentScreen(order: widget.order)));
    } else {
      submitOrder(context, widget.order);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCourt = widget.order.isCourt;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Biên lai thanh toán'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OrderSummaryCard(order: widget.order),
          const SizedBox(height: 16),
          const SectionLabel('Hình thức thanh toán'),
          _option(Icons.qr_code_2, 'Chuyển khoản', 'Quét mã QR bằng app ngân hàng', _transfer, () => setState(() => _transfer = true)),
          const SizedBox(height: 10),
          _option(Icons.payments_outlined, 'Thanh toán trực tiếp', isCourt ? 'Trả tại sân khi đến chơi' : 'Trả tại quầy khi đến tham gia', !_transfer,
              () => setState(() => _transfer = false)),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: _continue, child: const Text('Tiếp tục')),
        ],
      ),
    );
  }

  Widget _option(IconData icon, String title, String sub, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? AppColors.lightGreen : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.darkGreen, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(sub, style: AppStyles.muted),
                  ],
                ),
              ),
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.darkGreen : AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gửi đơn (giả): lưu vào "Hoạt động của tôi" + danh sách đơn của Admin
/// (cùng 1 đơn, nên admin duyệt / từ chối thì khách thấy ngay), rồi mở màn Gửi yêu cầu.
/// TODO(Bảo): thay bằng BookingService.createCourtBooking / registerTournament.
void submitOrder(BuildContext context, MockOrder order) {
  MockData.myOrders.insert(0, order); // khách: Hoạt động của tôi
  MockData.adminOrders.insert(0, order); // admin: Đơn đặt, Trang chủ "Cần duyệt ngay"
  if (!order.isCourt) {
    final t = order.tournament!;
    if (t.left > 0) t.left--; // giữ suất ngay khi gửi đăng ký
  }
  MockData.notifyAdmin(); // các màn admin đang mở tự vẽ lại, cập nhật số trên tab Đơn đặt
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => PaymentSuccessScreen(order: order)),
    (route) => route.isFirst,
  );
}