import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../user_shell.dart';
import 'receipt_screen.dart';

/// Module C (Bảo) – Hoạt động của tôi: tab Sân / Giải đấu.
/// TODO(Bảo): thay MockData.myOrders bằng BookingService.getMine().
class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key, this.initialType = OrderType.court});
  final OrderType initialType;

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  late OrderType _type = widget.initialType;

  @override
  Widget build(BuildContext context) {
    final all = MockData.myOrders;
    final list = all.where((o) => o.type == _type).toList();
    final nCourt = all.where((o) => o.isCourt).length;
    final nTour = all.length - nCourt;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Hoạt động của tôi'),
      body: Column(
        children: [
          ChipRow(
            labels: ['Sân ($nCourt)', 'Giải đấu ($nTour)'],
            index: _type == OrderType.court ? 0 : 1,
            onChanged: (i) => setState(() => _type = i == 0 ? OrderType.court : OrderType.tournament),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyView(
                    message: _type == OrderType.court ? 'Bạn chưa đặt sân nào.' : 'Bạn chưa đăng ký giải nào.',
                    actionText: _type == OrderType.court ? 'Tìm sân' : 'Xem giải đấu',
                    onAction: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => UserShell(initialTab: _type == OrderType.court ? 0 : 2)),
                      (_) => false,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _item(list[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _item(MockOrder o) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(order: o))).then((_) => setState(() {})),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: SportTag(sport: o.sport, short: true)),
              const SizedBox(width: 8),
              Expanded(child: Text(o.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
              const SizedBox(width: 8),
              StatusBadge(status: o.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            o.isCourt ? 'Sân ${o.court} · ${o.dateText} · ${o.timeText}' : 'Ngày thi đấu ${formatDate(o.tournament!.date)}',
            style: AppStyles.muted,
          ),
          const SizedBox(height: 2),
          Text(o.payByTransfer ? 'Chuyển khoản' : 'Thanh toán trực tiếp',
              style: const TextStyle(fontSize: 12, color: AppColors.darkGreen, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}