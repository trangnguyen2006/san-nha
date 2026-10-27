import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/fake_qr.dart';
import '../../../widgets/headers.dart';
import 'payment_screen.dart';

/// Module C (Bảo) – Mã QR chuyển khoản, đếm ngược 10 phút.
class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key, required this.order});
  final MockOrder order;

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  int _left = 600;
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

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Quét mã để thanh toán'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          const Text('Số tiền cần thanh toán', textAlign: TextAlign.center, style: AppStyles.muted),
          Text(formatMoney(o.total), textAlign: TextAlign.center, style: AppStyles.price.copyWith(fontSize: 26)),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
              child: FakeQr(seed: o.code),
            ),
          ),
          const SizedBox(height: 12),
          Text('SÂN NHÀ · ${o.title}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(style: AppStyles.muted, children: [
              const TextSpan(text: 'Nội dung chuyển khoản: '),
              TextSpan(text: o.code, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w700)),
            ]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(style: AppStyles.muted, children: [
              const TextSpan(text: 'Mã hết hạn sau '),
              TextSpan(text: '${_left ~/ 60}:${two(_left % 60)}', style: AppStyles.price),
            ]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _left == 0 ? null : () => submitOrder(context, o), child: const Text('Tôi đã thanh toán')),
        ],
      ),
    );
  }
}