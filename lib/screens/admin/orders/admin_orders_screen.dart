import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../services/api_client.dart';
import '../../../services/booking_service.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../reconcile/admin_reconcile_screen.dart';
import '../widgets/admin_booking_card.dart';
import '../widgets/admin_booking_labels.dart';
import '../widgets/booking_actions.dart';

/// Module D (Công) – Đơn đặt: tab Sân / Giải đấu, lọc trạng thái, lọc theo giải / sân.
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({
    super.key,
    this.initialStatus,
    this.initialType = 'court',
    this.tournamentId,
    this.venueId,
    this.showBack = false,
  });

  final String? initialStatus; // null = Tất cả · pending | unpaid | approved | rejected | cancelled
  final String initialType; // court | tournament
  final String? tournamentId; // lọc theo 1 giải
  final String? venueId; // lọc theo 1 sân
  final bool showBack;

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  late String _type = widget.tournamentId != null ? 'tournament' : widget.initialType;
  late String? _status = widget.initialStatus;
  late String? _tourId = widget.tournamentId;
  late String? _venueId = widget.venueId;

  late Future<List<Booking>> _future = BookingService().getAll();

  // 'unpaid' = đơn chuyển khoản chưa nhận đủ tiền
  // 'rejected' = từ chối khi đang chờ · 'cancelled' = hủy sau khi đã duyệt
  static const _statusList = <String?>[null, 'pending', 'unpaid', 'approved', 'rejected', 'cancelled'];
  static const _statusLabel = ['Tất cả', 'Chờ duyệt', 'Chưa nhận tiền', 'Đã duyệt', 'Từ chối', 'Đã hủy'];

  @override
  void initState() {
    super.initState();
    adminBookingsRevision.addListener(_reload);
  }

  @override
  void dispose() {
    adminBookingsRevision.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final f = BookingService().getAll();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {} // lỗi đã hiện bằng ErrorView
  }

  static bool _match(Booking b, String? status) => switch (status) {
        null => true,
        'unpaid' => isUnpaidTransfer(b),
        'rejected' => b.isCancelled && b.cancelType == 'rejected',
        'cancelled' => b.isCancelled && b.cancelType != 'rejected',
        _ => b.status == status,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GreenTitleHeader(
            title: 'Đơn đặt',
            subtitle: 'Duyệt, từ chối và theo dõi đơn của khách',
            showBack: widget.showBack,
            action: HeaderActionButton(
              label: 'Đối soát',
              icon: Icons.upload_file,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReconcileScreen())),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Booking>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting && !snap.hasData) return const LoadingView();
                if (snap.hasError) {
                  final e = snap.error;
                  return ErrorView(message: e is ApiException ? e.message : '$e', onRetry: _reload);
                }
                return _content(snap.data ?? const []);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(List<Booking> all) {
    var base = all.where((b) => b.type == _type).toList();
    if (_tourId != null) base = base.where((b) => b.tournamentId == _tourId).toList();
    if (_venueId != null) base = base.where((b) => b.venueId == _venueId).toList();
    int cnt(String? s) => base.where((b) => _match(b, s)).length;

    // Đơn chờ duyệt lên đầu, còn lại mới nhất trước
    final list = base.where((b) => _match(b, _status)).toList()
      ..sort((a, b) {
        final p = (a.isPending ? 0 : 1) - (b.isPending ? 0 : 1);
        if (p != 0) return p;
        final ta = a.createdAt, tb = b.createdAt;
        return (ta == null || tb == null) ? 0 : tb.compareTo(ta);
      });
    final nCourt = all.where((b) => b.isCourt).length;

    String? filterName;
    if (_tourId != null) {
      filterName = all.where((b) => b.tournamentId == _tourId).map((b) => b.tournamentName).firstOrNull ?? 'Giải đã chọn';
    } else if (_venueId != null) {
      filterName = all.where((b) => b.venueId == _venueId).map((b) => b.venueName).firstOrNull ?? 'Sân đã chọn';
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SegmentTabs(
            labels: ['Sân ($nCourt)', 'Giải đấu (${all.length - nCourt})'],
            index: _type == 'court' ? 0 : 1,
            onChanged: (i) => setState(() {
              _type = i == 0 ? 'court' : 'tournament';
              _tourId = null;
              _venueId = null;
            }),
          ),
        ),
        if (filterName != null)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(TextSpan(style: const TextStyle(fontSize: 12), children: [
                    const TextSpan(text: 'Đang lọc: '),
                    TextSpan(text: filterName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ])),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _tourId = null;
                    _venueId = null;
                  }),
                  icon: const Icon(Icons.close, size: 16),
                  tooltip: 'Bỏ lọc',
                ),
              ],
            ),
          ),
        ChipRow(
          labels: [for (int i = 0; i < _statusList.length; i++) '${_statusLabel[i]} (${cnt(_statusList[i])})'],
          index: _statusList.indexOf(_status),
          onChanged: (i) => setState(() => _status = _statusList[i]),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: list.isEmpty
                ? ListView(children: [
                    EmptyView(
                      icon: Icons.inbox_outlined,
                      message: 'Không có đơn ${_status == null ? '' : '${_statusLabel[_statusList.indexOf(_status)].toLowerCase()} '}nào.',
                    ),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => AdminBookingCard(key: ValueKey(list[i].id), booking: list[i]),
                  ),
          ),
        ),
      ],
    );
  }
}
