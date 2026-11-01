import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../models/tournament.dart';
import '../../../services/api_client.dart';
import '../../../services/booking_service.dart';
import '../../../services/tournament_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../widgets/admin_booking_labels.dart';
import '../widgets/booking_actions.dart';

/// Module D (Công) – Chi tiết đơn.
/// Chờ duyệt: Duyệt / Từ chối · Đã duyệt: Hủy đơn · Đã hủy: chỉ xem.
/// Đơn chuyển khoản: hiện trạng thái tiền + nút Đánh dấu đã nhận tiền.
class AdminOrderDetailScreen extends StatefulWidget {
  /// Mở từ danh sách đơn: hiện ngay đơn có sẵn rồi tải lại bản mới nhất.
  AdminOrderDetailScreen({super.key, required Booking this.booking}) : bookingId = booking.id;

  /// Mở từ màn Đối soát: chỉ có id đơn.
  const AdminOrderDetailScreen.byId(this.bookingId, {super.key}) : booking = null;

  final String bookingId;
  final Booking? booking;

  @override
  State<AdminOrderDetailScreen> createState() => _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState extends State<AdminOrderDetailScreen> {
  late Booking? _b = widget.booking;
  Tournament? _tour;
  Object? _error;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    adminBookingsRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    adminBookingsRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    if (!_loading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final b = await BookingService().getOne(widget.bookingId);
      Tournament? t;
      if (!b.isCourt && b.tournamentId != null) {
        t = await TournamentService().getOne(b.tournamentId!);
      }
      if (!mounted) return;
      setState(() {
        _b = b;
        _tour = t;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _act(Future<Booking?> Function(BuildContext, Booking) action) async {
    setState(() => _busy = true);
    final updated = await action(context, _b!);
    if (!mounted) return;
    setState(() {
      if (updated != null) _b = updated;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = _b;
    Widget? footer;
    if (b != null && !_loading && _error == null) {
      if (b.isPending) {
        footer = BottomBar(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(style: dangerOutlinedStyle(), onPressed: _busy ? null : () => _act(rejectBooking), child: const Text('Từ chối')),
              ),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(onPressed: _busy ? null : () => _act(approveBooking), child: const Text('Duyệt'))),
            ],
          ),
        );
      } else if (b.isApproved) {
        footer = BottomBar(
          child: OutlinedButton(style: dangerOutlinedStyle(), onPressed: _busy ? null : () => _act(cancelBooking), child: const Text('Hủy đơn')),
        );
      }
    }

    return Scaffold(
      appBar: const SubPageAppBar(title: 'Chi tiết đơn'),
      bottomNavigationBar: footer,
      body: _loading || b == null
          ? (_error != null ? _errorView() : const LoadingView())
          : _error != null
              ? _errorView()
              : RefreshIndicator(onRefresh: _load, child: _body(b)),
    );
  }

  Widget _errorView() =>
      ErrorView(message: _error is ApiException ? (_error as ApiException).message : '$_error', onRetry: _load);

  Widget _body(Booking b) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: StatusCircle(kind: kindOfBooking(b), icon: iconOfBooking(b))),
        const SizedBox(height: 8),
        Text(statusTextOf(b), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        Text(kindTextOf(b), textAlign: TextAlign.center, style: AppStyles.muted),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: b.isCourt
                ? [
                    KeyValueRow(label: 'Sân', value: b.venueName ?? ''),
                    KeyValueRow(label: 'Sân con', value: 'Sân ${b.court ?? ''}'),
                    KeyValueRow(label: 'Hình thức đặt', value: b.mode == 'cd' ? 'Cố định' : 'Vãng lai'),
                    KeyValueRow(label: 'Người đặt', value: b.userName),
                    KeyValueRow(label: 'Điện thoại', value: b.userPhone),
                  ]
                : [
                    KeyValueRow(label: 'Giải đấu', value: b.tournamentName ?? ''),
                    if (_tour != null) ...[
                      KeyValueRow(label: 'Ngày thi đấu', value: _tour!.dateText),
                      KeyValueRow(label: 'Thể thức', value: _tour!.format),
                    ],
                    KeyValueRow(label: 'Người đăng ký', value: b.userName),
                    KeyValueRow(label: 'Điện thoại', value: b.userPhone),
                  ],
          ),
        ),
        if (b.isCourt) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Lịch khách đã chọn', style: AppStyles.section),
                const SizedBox(height: 6),
                if (b.mode != 'cd') ...[
                  if (DateTime.tryParse(b.start ?? '') case final d?)
                    Text('${weekdayLong(d)}, ${formatDate(d)}', style: AppStyles.muted),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final r in hoursText(b).split(', '))
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(color: AppColors.lightGreen, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
                          child: Text(r, style: const TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ] else ...[
                  KeyValueRow(label: 'Thời gian', value: scheduleTextOf(b).split(' · ').first),
                  KeyValueRow(label: 'Thứ trong tuần', value: weekdaysText(b)),
                  KeyValueRow(label: 'Số buổi', value: '${b.sessions} buổi'),
                  KeyValueRow(label: 'Khung giờ', value: hoursText(b)),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              KeyValueRow(label: 'Tổng cộng', value: formatMoney(b.total), valueStyle: AppStyles.price.copyWith(fontSize: 17)),
              KeyValueRow(label: 'Hình thức', value: b.payLabel),
              if (b.isTransfer) ...[
                if (b.isPending) Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    const Text('Thanh toán', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    const Spacer(),
                    AdminPaymentBadge(booking: b),
                  ]),
                ),
                if (b.paidAmount != null && b.paymentStatus != 'unpaid') KeyValueRow(label: 'Đã nhận', value: formatMoney(b.paidAmount!)),
                if (b.paymentRef != null && b.paymentRef!.isNotEmpty) KeyValueRow(label: 'Mã giao dịch', value: b.paymentRef!),
                if (b.isPaid && b.paidAt != null)
                  KeyValueRow(label: 'Thời gian nhận', value: '${formatDate(b.paidAt!)} ${formatHourMinute(b.paidAt!)}'),
              ],
              KeyValueRow(label: b.isCourt ? 'Mã đặt chỗ' : 'Mã đăng ký', value: b.code),
              KeyValueRow(label: 'Thời gian tạo', value: createdTextOf(b)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (b.isTransfer && b.paymentStatus == 'mismatch' && b.paidAmount != null) ...[
          NoteBox(
            kind: NoteKind.warn,
            text: 'Khách chuyển ${formatMoney(b.paidAmount!)}, đơn cần ${formatMoney(b.total)} '
                '(lệch ${formatMoney((b.total - b.paidAmount!).abs())}). Liên hệ khách trước khi duyệt.',
          ),
          const SizedBox(height: 12),
        ],
        if (isUnpaidTransfer(b)) ...[
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _act(markPaidBooking),
            icon: const Icon(Icons.price_check, size: 18),
            label: const Text('Đánh dấu đã nhận tiền'),
          ),
          const SizedBox(height: 12),
        ],
        if (b.isPending)
          NoteBox(
            kind: NoteKind.warn,
            text: b.isCourt
                ? 'Khung giờ này đang được giữ cho khách đến khi bạn duyệt hoặc từ chối. Khách khác không đặt trùng được.'
                : 'Suất này đang được giữ cho khách đến khi bạn duyệt hoặc từ chối.',
          ),
        if (b.isCancelled)
          Text(
            '${switch (b.cancelType) {
              'rejected' => 'Đơn bị từ chối khi đang chờ duyệt.',
              'expired' => 'Đơn tự hủy vì khách không chuyển khoản trong thời gian giữ chỗ.',
              _ => 'Đơn bị hủy sau khi đã duyệt.',
            }} Không còn thao tác.',
            textAlign: TextAlign.center,
            style: AppStyles.muted,
          ),
      ],
    );
  }
}
