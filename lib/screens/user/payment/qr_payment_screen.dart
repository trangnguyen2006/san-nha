import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../services/booking_service.dart';
import '../../../services/payment_service.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/headers.dart';
import 'payment_success_screen.dart';

/// Thời gian giữ mã QR.
const qrHoldSeconds = 5 * 60;

/// Bao lâu hỏi lại server một lần xem tiền đã vào chưa.
const _pollEvery = Duration(seconds: 4);

/// Module C (Bảo) – Mã VietQR chuyển khoản cho đơn vừa tạo, đếm ngược 5 phút.
/// Nội dung chuyển khoản là mã đơn (SNxxxxxxx). SePay báo tiền vào cho server,
/// màn này hỏi lại đơn định kỳ: nhận đủ tiền thì tự sang màn thành công.
class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key, required this.booking});
  final Booking booking;

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  int _left = qrHoldSeconds;
  Timer? _timer;
  Timer? _poll;
  bool _checking = false;

  late Booking _b = widget.booking;
  BankInfo? _bank;
  String? _bankError;

  @override
  void initState() {
    super.initState();
    _loadBank();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
    // Vẫn hỏi tiếp sau khi hết giờ: khách có thể chuyển trễ.
    _poll = Timer.periodic(_pollEvery, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _loadBank() async {
    setState(() => _bankError = null);
    try {
      final bank = await PaymentService().getBankInfo();
      if (mounted) setState(() => _bank = bank);
    } catch (e) {
      if (mounted) setState(() => _bankError = '$e');
    }
  }

  /// Hỏi lại đơn; lỗi mạng thì bỏ qua, lần sau hỏi tiếp.
  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final b = await BookingService().getOne(_b.id);
      if (!mounted) return;
      setState(() => _b = b);
      if (b.isPaid) _done();
    } catch (_) {
    } finally {
      _checking = false;
    }
  }

  /// Bấm "Tôi đã thanh toán": báo server để đơn không bị tự hủy khi hết 5 phút.
  /// Lỗi mạng thì vẫn sang màn sau, admin đối soát sao kê như thường.
  Future<void> _claimPaid() async {
    try {
      _b = await BookingService().claimPaid(_b.id);
    } catch (_) {}
    if (mounted) _done();
  }

  void _done() {
    _poll?.cancel();
    _timer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PaymentSuccessScreen(booking: _b)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = _b;
    final title = (b.isCourt ? b.venueName : b.tournamentName) ?? '';
    final expired = _left == 0;
    final mismatch = b.paymentStatus == 'mismatch';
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
                width: 238,
                height: 238,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(16)),
                child: _qr(b),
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
            ),
          const SizedBox(height: 12),
          if (_bank != null)
            AppCard(
              child: Column(
                children: [
                  KeyValueRow(label: 'Ngân hàng', value: _bank!.bank),
                  KeyValueRow(label: 'Số tài khoản', value: _bank!.accountNumber),
                  if (_bank!.accountName.isNotEmpty) KeyValueRow(label: 'Chủ tài khoản', value: _bank!.accountName),
                ],
              ),
            ),
          const SizedBox(height: 12),
          if (mismatch)
            NoteBox(
              kind: NoteKind.bad,
              text: 'Đã nhận ${formatMoney(b.paidAmount ?? 0)}, chưa khớp số tiền của đơn. '
                  'Chủ sân sẽ kiểm tra và liên hệ bạn, kèm mã ${b.code}.',
            )
          else if (expired)
            NoteBox(
              kind: NoteKind.warn,
              text: 'Mã QR đã hết hạn. Nếu bạn đã chuyển khoản với nội dung ${b.code}, '
                  'đơn sẽ tự được xác nhận khi tiền vào. Xem trạng thái trong Hoạt động của tôi.',
            )
          else
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.darkGreen)),
                SizedBox(width: 8),
                Text('Đang chờ xác nhận chuyển khoản...', style: AppStyles.muted),
              ],
            ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: expired || mismatch ? _done : _claimPaid,
            child: Text(expired || mismatch ? 'Xem đơn của tôi' : 'Tôi đã thanh toán'),
          ),
        ],
      ),
    );
  }

  /// Ảnh VietQR; đang tải tài khoản / lỗi thì hiện chữ thay ảnh.
  Widget _qr(Booking b) {
    if (_bankError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_bankError!, textAlign: TextAlign.center, style: AppStyles.muted),
            TextButton(onPressed: _loadBank, child: const Text('Thử lại')),
          ],
        ),
      );
    }
    final bank = _bank;
    if (bank == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.darkGreen));
    }
    return Image.network(
      bank.qrUrl(amount: b.total, content: b.code),
      fit: BoxFit.contain,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.darkGreen)),
      errorBuilder: (_, _, _) => const Center(
        child: Text('Không tải được mã QR. Hãy chuyển khoản theo thông tin bên dưới.', textAlign: TextAlign.center, style: AppStyles.muted),
      ),
    );
  }
}
