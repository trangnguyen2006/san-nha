import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/fake_qr.dart';
import '../../../widgets/headers.dart';
import 'payment_success_screen.dart';

/// Thời gian giữ mã QR.
const qrHoldSeconds = 5 * 60;

/// Module C (Bảo) – Mã QR chuyển khoản cho đơn vừa tạo, đếm ngược 5 phút.
/// Nội dung chuyển khoản là mã đơn (SNxxxxxxx) để admin đối soát sao kê.
class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key, required this.booking});
  final Booking booking;

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  int _left = qrHoldSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _done() => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PaymentSuccessScreen(booking: widget.booking)),
      );

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final title = (b.isCourt ? b.venueName : b.tournamentName) ?? '';
    final expired = _left == 0;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Quét mã để thanh toán'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          const Text('Số tiền cần thanh toán', textAlign: TextAlign.center, style: AppStyles.muted),
          Text(formatMoney(b.total), textAlign: TextAlign.center, style: AppStyles.price.copyWith(fontSize: 26)),
          const SizedBox(height: 14),
          Center(
            child: Opacity(
              opacity: expired ? 0.25 : 1,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
                child: FakeQr(seed: b.code),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('SÂN NHÀ · $title', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(style: AppStyles.muted, children: [
              const TextSpan(text: 'Nội dung chuyển khoản: '),
              TextSpan(text: b.code, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
            ]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          if (!expired)
            Text.rich(
              TextSpan(style: AppStyles.muted, children: [
                const TextSpan(text: 'Mã hết hạn sau '),
                TextSpan(text: '${_left ~/ 60}:${two(_left % 60)}', style: AppStyles.price),
              ]),
              textAlign: TextAlign.center,
            )
          else ...[
            const SizedBox(height: 8),
            NoteBox(
              kind: NoteKind.warn,
              text: 'Mã QR đã hết hạn. Nếu bạn đã chuyển khoản với nội dung ${b.code}, '
                  'chủ sân sẽ đối soát và duyệt đơn. Xem trạng thái trong Hoạt động của tôi.',
            ),
          ],
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _done, child: Text(expired ? 'Xem đơn của tôi' : 'Tôi đã thanh toán')),
        ],
      ),
    );
  }
}
