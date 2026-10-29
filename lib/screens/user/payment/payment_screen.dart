import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/booking.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import 'order_draft.dart';
import 'payment_success_screen.dart';
import 'qr_payment_screen.dart';

/// Module C (Bảo) – Biên lai thanh toán: xem lại đơn, chọn cách thanh toán.
/// Bấm Tiếp tục mới gửi đơn lên server (BookingService) để có mã SN thật:
/// chuyển khoản -> màn QR với mã đó, trực tiếp -> màn Gửi yêu cầu.
class PaymentScreen extends StatefulWidget {
  /// Đăng ký giải từ màn Chi tiết giải (Module B) – còn truyền MockOrder.
  PaymentScreen({super.key, required MockOrder order}) : draft = OrderDraft.fromMock(order);

  const PaymentScreen.draft({super.key, required this.draft});

  final OrderDraft draft;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _transfer = true;
  bool _sending = false;
  String? _error;

  Future<void> _continue() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    final Booking booking;
    try {
      booking = await widget.draft.submit(transfer: _transfer);
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = '$e';
        });
      }
      return;
    }
    if (!mounted) return;
    // Đơn đã tạo xong: bỏ các màn chọn lịch / thanh toán khỏi lịch sử.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => booking.isTransfer ? QrPaymentScreen(booking: booking) : PaymentSuccessScreen(booking: booking),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCourt = widget.draft.isCourt;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Biên lai thanh toán'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          OrderSummary.draft(widget.draft),
          const SizedBox(height: 16),
          const SectionLabel('Hình thức thanh toán'),
          _option(Icons.qr_code_2, 'Chuyển khoản', 'Quét mã QR bằng app ngân hàng', _transfer, () => setState(() => _transfer = true)),
          const SizedBox(height: 10),
          _option(Icons.payments_outlined, 'Thanh toán trực tiếp', isCourt ? 'Trả tại sân khi đến chơi' : 'Trả tại quầy khi đến tham gia', !_transfer,
              () => setState(() => _transfer = false)),
          if (_error != null) ...[
            const SizedBox(height: 14),
            NoteBox(kind: NoteKind.bad, text: _error!),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _sending ? null : _continue,
            child: _sending
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Tiếp tục'),
          ),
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
        onTap: _sending ? null : onTap,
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
