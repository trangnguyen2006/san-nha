import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/booking.dart';
import '../../../services/api_client.dart';
import '../../../services/booking_service.dart';
import '../../../services/tournament_service.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/payment_info.dart';
import '../../../widgets/state_views.dart';
import '../payment/order_draft.dart';
import 'my_activity_screen.dart';

/// Module C (Bảo) – Biên lai: 3 trạng thái Chờ duyệt / Đã duyệt / Đã hủy.
/// Mở bằng đơn có sẵn [ReceiptScreen] (luôn tải lại bản mới nhất)
/// hoặc bằng mã đơn [ReceiptScreen.byCode] (từ màn Thông báo).
class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required Booking this.booking}) : code = null;
  const ReceiptScreen.byCode({super.key, required String this.code}) : booking = null;

  final Booking? booking;
  final String? code;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _service = BookingService();

  late Booking? _b = widget.booking;
  String? _error;
  String? _phone; // SĐT sân để khách gọi khi cần hỗ trợ
  Sport? _sport;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Booking> _fetch() async {
    final b = widget.booking;
    if (b != null) return _service.getOne(b.id);
    final mine = await _service.getMine();
    return mine.firstWhere(
      (x) => x.code == widget.code,
      orElse: () => throw ApiException(404, 'Không tìm thấy đơn ${widget.code}.'),
    );
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final b = await _fetch();
      if (!mounted) return;
      setState(() => _b = b);
      _loadExtras(b);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  /// SĐT và môn của sân: lỗi thì bỏ qua, biên lai vẫn hiện đủ.
  Future<void> _loadExtras(Booking b) async {
    try {
      final venueId = b.isCourt ? b.venueId : (await TournamentService().getOne(b.tournamentId ?? '')).venueId;
      final v = await VenueService().getOne(venueId ?? '');
      if (mounted) setState(() => _phone = v.phone);
    } catch (_) {}
    final sports = await loadSports();
    if (mounted) setState(() => _sport = sportOf(b, sports));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Biên lai'),
      body: _body(),
    );
  }

  Widget _body() {
    final b = _b;
    if (b == null) {
      return _error != null ? ErrorView(message: _error!, onRetry: _load) : const LoadingView();
    }
    final head = b.isApproved
        ? (b.isCourt ? 'Đã được duyệt' : 'Đã được xác nhận')
        : b.isCancelled
            ? (b.cancelType == 'rejected'
                ? (b.isCourt ? 'Đơn bị từ chối' : 'Đăng ký bị từ chối')
                : b.isExpired
                    ? 'Hết hạn giữ chỗ'
                    : (b.isCourt ? 'Đơn đã bị hủy' : 'Đăng ký đã bị hủy'))
            : 'Đang chờ duyệt';
    final contact = _phone == null ? 'liên hệ chủ sân' : 'gọi $_phone';

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (_error != null) ...[
            NoteBox(kind: NoteKind.bad, text: _error!),
            const SizedBox(height: 10),
          ],
          Center(child: StatusCircle(kind: kindOfBooking(b), icon: iconOfBooking(b))),
          const SizedBox(height: 10),
          Text(head, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(b.isTransfer ? 'Chuyển khoản' : 'Thanh toán trực tiếp khi đến', textAlign: TextAlign.center, style: AppStyles.muted),
          const SizedBox(height: 14),
          OrderSummary.booking(b, sport: _sport),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                KeyValueRow(label: 'Trạng thái', value: b.statusLabel),
                PaymentInfo(booking: b),
                KeyValueRow(label: b.isCourt ? 'Mã đặt chỗ' : 'Mã đăng ký', value: b.code),
                KeyValueRow(label: 'Thời gian tạo', value: createdTextOf(b)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (b.isCancelled)
            NoteBox(
              kind: NoteKind.bad,
              text: '${b.cancelType == 'rejected' ? 'Chủ sân đã từ chối đơn này.' : b.isExpired ? 'Đơn tự hủy vì quá 5 phút chưa thanh toán.' : 'Chủ sân đã hủy đơn này.'} '
                  '${b.isTransfer ? 'Nếu bạn đã chuyển khoản,' : 'Cần hỗ trợ,'} $contact kèm mã ${b.code}.',
            )
          else if (b.isPending)
            NoteBox(
              kind: NoteKind.warn,
              text: b.isTransfer && !b.isPaid
                  ? 'Chủ sân đang đối soát tiền theo nội dung chuyển khoản ${b.code}. Bạn sẽ nhận thông báo khi đơn được duyệt.'
                  : (b.isCourt
                      ? 'Khung giờ đang được giữ cho bạn trong lúc chờ chủ sân duyệt. Bạn sẽ nhận thông báo khi đơn được duyệt.'
                      : 'Suất đang được giữ cho bạn trong lúc chờ ban tổ chức xác nhận. Bạn sẽ nhận thông báo khi được xác nhận.'),
            ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Quay lại')),
        ],
      ),
    );
  }
}
