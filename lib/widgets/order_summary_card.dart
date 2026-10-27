import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../mock/mock_data.dart';
import 'badges.dart';
import 'cards.dart';

/// Thẻ tóm tắt đơn (Biên lai thanh toán, Gửi yêu cầu, Biên lai)
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order});
  final MockOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final rows = <Widget>[];
    if (o.isCourt) {
      rows.addAll([
        KeyValueRow(label: 'Ngày', value: o.dateText),
        if (o.isFixed) KeyValueRow(label: 'Thứ trong tuần', value: o.weekdaysText),
        if (o.isFixed) KeyValueRow(label: 'Số buổi', value: '${o.sessions.length} buổi'),
        KeyValueRow(label: 'Giờ', value: o.timeText),
        KeyValueRow(label: 'Người đặt', value: o.customerName),
      ]);
    } else {
      final t = o.tournament!;
      rows.addAll([
        KeyValueRow(label: 'Ngày thi đấu', value: formatDate(t.date)),
        KeyValueRow(label: 'Địa điểm', value: t.venue.name),
        KeyValueRow(label: 'Thể thức', value: t.format),
        KeyValueRow(label: 'Người đăng ký', value: o.customerName),
      ]);
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: SportTag(sport: o.sport, short: true)),
              const SizedBox(width: 8),
              Expanded(child: Text(o.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            o.isCourt ? 'Sân ${o.court} · ${o.modeText}' : 'Giải đấu ${o.sport.label.toLowerCase()}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          ...rows,
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1, color: AppColors.border)),
          Row(
            children: [
              const Text('Tổng cộng', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(formatMoney(o.total), style: AppStyles.price.copyWith(fontSize: 17)),
            ],
          ),
        ],
      ),
    );
  }
}