import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/badges.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import 'widgets/admin_order_card.dart';

/// Module D (Trang) – Chi tiết đơn: Duyệt / Từ chối / Hủy.
class AdminOrderDetailScreen extends StatelessWidget {
  const AdminOrderDetailScreen({super.key, required this.order});
  final MockOrder order;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockData.adminRevision,
      builder: (context, _, __) {
        final o = order;
        final kind = o.isCourt ? 'Đặt sân · ${o.modeText}' : 'Giải đấu · ${o.sport.label}';
        Widget? footer;
        if (o.status == OrderStatus.pending) {
          footer = BottomBar(
            child: Row(
              children: [
                Expanded(child: OutlinedButton(style: dangerOutlinedStyle(), onPressed: () => rejectOrder(context, o), child: const Text('Từ chối'))),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton(onPressed: () => approveOrder(context, o), child: const Text('Duyệt'))),
              ],
            ),
          );
        } else if (o.status == OrderStatus.approved) {
          footer = BottomBar(
            child: OutlinedButton(style: dangerOutlinedStyle(), onPressed: () => cancelOrder(context, o), child: const Text('Hủy đơn')),
          );
        }

        return Scaffold(
          appBar: const SubPageAppBar(title: 'Chi tiết đơn'),
          bottomNavigationBar: footer,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: StatusCircle(kind: kindOfStatus(o.status), icon: iconOfStatus(o.status))),
              const SizedBox(height: 8),
              Text(o.status.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(kind, textAlign: TextAlign.center, style: AppStyles.muted),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  children: o.isCourt
                      ? [
                          KeyValueRow(label: 'Sân', value: o.venue!.name),
                          KeyValueRow(label: 'Sân con', value: 'Sân ${o.court}'),
                          KeyValueRow(label: 'Hình thức đặt', value: o.modeText),
                          KeyValueRow(label: 'Người đặt', value: o.customerName),
                          KeyValueRow(label: 'Điện thoại', value: o.phone),
                        ]
                      : [
                          KeyValueRow(label: 'Giải đấu', value: o.tournament!.name),
                          KeyValueRow(label: 'Ngày thi đấu', value: formatDate(o.tournament!.date)),
                          KeyValueRow(label: 'Thể thức', value: o.tournament!.format),
                          KeyValueRow(label: 'Người đăng ký', value: o.customerName),
                          KeyValueRow(label: 'Điện thoại', value: o.phone),
                        ],
                ),
              ),
              if (o.isCourt) ...[
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lịch khách đã chọn', style: AppStyles.section),
                      const SizedBox(height: 6),
                      if (!o.isFixed) ...[
                        Text('${weekdayLong(o.start)}, ${formatDate(o.start)}', style: AppStyles.muted),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final r in timeRangesText(o.slots, sep: ' – ').split(', '))
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(color: AppColors.lightGreen, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
                                child: Text(r, style: const TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ] else ...[
                        KeyValueRow(label: 'Thời gian', value: '${formatDate(o.start)} → ${formatDate(o.end)}'),
                        KeyValueRow(label: 'Thứ trong tuần', value: o.weekdaysText),
                        KeyValueRow(label: 'Số buổi', value: '${o.sessions.length} buổi'),
                        KeyValueRow(label: 'Khung giờ', value: o.timeText),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  children: [
                    KeyValueRow(label: 'Tổng cộng', value: formatMoney(o.total), valueStyle: AppStyles.price.copyWith(fontSize: 17)),
                    KeyValueRow(label: 'Hình thức', value: o.payByTransfer ? 'Chuyển khoản' : 'Thanh toán trực tiếp'),
                    KeyValueRow(label: o.isCourt ? 'Mã đặt chỗ' : 'Mã đăng ký', value: o.code),
                    KeyValueRow(label: 'Thời gian tạo', value: '${formatDate(o.created)} ${formatHourMinute(o.created)}'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (o.status == OrderStatus.pending)
                NoteBox(
                  kind: NoteKind.warn,
                  text: o.isCourt
                      ? 'Khung giờ này đang được giữ cho khách đến khi bạn duyệt hoặc từ chối. Khách khác không đặt trùng được.'
                      : 'Suất này đang được giữ cho khách đến khi bạn duyệt hoặc từ chối.',
                ),
              if (o.status == OrderStatus.cancelled)
                Text(
                  '${o.rejected ? 'Đơn bị từ chối khi đang chờ duyệt.' : 'Đơn bị hủy sau khi đã duyệt.'} Không còn thao tác.',
                  textAlign: TextAlign.center,
                  style: AppStyles.muted,
                ),
            ],
          ),
        );
      },
    );
  }
}