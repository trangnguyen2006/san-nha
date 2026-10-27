import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import 'widgets/admin_order_card.dart';

/// Module D (Trang) – Đơn đặt: tab Sân / Giải đấu, lọc trạng thái.
/// TODO(Trang): thay MockData.adminOrders bằng BookingService (admin).
class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({
    super.key,
    this.initialStatus,
    this.initialType = OrderType.court,
    this.tournamentId,
    this.venueId,
    this.showBack = false,
  });

  final OrderStatus? initialStatus; // null = Tất cả
  final OrderType initialType;
  final String? tournamentId; // lọc theo 1 giải
  final String? venueId; // lọc theo 1 sân
  final bool showBack;

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  late OrderType _type = widget.tournamentId != null ? OrderType.tournament : widget.initialType;
  late OrderStatus? _status = widget.initialStatus;
  late String? _tourId = widget.tournamentId;
  late String? _venueId = widget.venueId;

  static const _statusList = <OrderStatus?>[null, OrderStatus.pending, OrderStatus.approved, OrderStatus.cancelled];
  static const _statusLabel = ['Tất cả', 'Chờ duyệt', 'Đã duyệt', 'Đã hủy'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: MockData.adminRevision,
        builder: (context, _, __) {
          final all = MockData.adminOrders;
          var base = all.where((o) => o.type == _type).toList();
          if (_tourId != null) base = base.where((o) => o.tournamentId == _tourId).toList();
          if (_venueId != null) base = base.where((o) => o.venueId == _venueId).toList();
          int cnt(OrderStatus? s) => s == null ? base.length : base.where((o) => o.status == s).length;
          final list = base.where((o) => _status == null || o.status == _status).toList()
            ..sort((a, b) {
              final p = (a.status == OrderStatus.pending ? 0 : 1) - (b.status == OrderStatus.pending ? 0 : 1);
              return p != 0 ? p : b.created.compareTo(a.created);
            });
          final nCourt = all.where((o) => o.isCourt).length;
          final filterName = _tourId != null
              ? MockData.tournamentById(_tourId!).name
              : _venueId != null
                  ? MockData.venueById(_venueId!).name
                  : null;

          return Column(
            children: [
              GreenTitleHeader(title: 'Đơn đặt', subtitle: 'Duyệt, từ chối và theo dõi đơn của khách', showBack: widget.showBack),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SegmentTabs(
                  labels: ['Sân ($nCourt)', 'Giải đấu (${all.length - nCourt})'],
                  index: _type == OrderType.court ? 0 : 1,
                  onChanged: (i) => setState(() {
                    _type = i == 0 ? OrderType.court : OrderType.tournament;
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
                labels: [for (int i = 0; i < 4; i++) '${_statusLabel[i]} (${cnt(_statusList[i])})'],
                index: _statusList.indexOf(_status),
                onChanged: (i) => setState(() => _status = _statusList[i]),
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyView(message: 'Không có đơn ${_status == null ? '' : '${_status!.label.toLowerCase()} '}nào.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => AdminOrderCard(order: list[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}