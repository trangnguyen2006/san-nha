import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../activity/receipt_screen.dart';

/// Thông báo (đơn được duyệt / bị từ chối)
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  Widget build(BuildContext context) {
    final list = MockData.notifications;
    final hasUnread = list.any((n) => !n.read);
    return Scaffold(
      appBar: SubPageAppBar(
        title: 'Thông báo',
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: () => setState(() {
                for (final n in list) {
                  n.read = true;
                }
              }),
              child: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: list.isEmpty
          ? const EmptyView(message: 'Chưa có thông báo nào.')
          : ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) {
                final n = list[i];
                final order = n.orderCode == null ? null : MockData.myOrderByCode(n.orderCode!);
                final bad = order?.status == OrderStatus.cancelled;
                return InkWell(
                  onTap: () {
                    setState(() => n.read = true);
                    if (order != null) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(order: order)));
                    }
                  },
                  child: Container(
                    color: n.read ? Colors.white : AppColors.lightGreen,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(color: bad ? AppColors.redBg : AppColors.okBg, shape: BoxShape.circle),
                          child: Icon(
                            order == null ? Icons.notifications_none : (bad ? Icons.block : Icons.check_circle_outline),
                            size: 20,
                            color: bad ? AppColors.red : AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(n.body, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                              const SizedBox(height: 4),
                              Text('${formatHourMinute(n.time)} · ${formatDayMonth(n.time)}', style: const TextStyle(fontSize: 11, color: AppColors.disabledText)),
                            ],
                          ),
                        ),
                        if (!n.read)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6, left: 8),
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}