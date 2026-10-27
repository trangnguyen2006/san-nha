import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../admin_order_detail_screen.dart';

// ---------------------------------------------------------------------------
// Thao tác duyệt / từ chối / hủy đơn (giả).
// TODO(Trang): thay bằng BookingService.approve / reject / cancel.
// ---------------------------------------------------------------------------

/// Gửi thông báo vào chuông của ĐÚNG khách đã đặt đơn khi admin đổi trạng thái.
/// (Đơn mẫu có sẵn của admin không thuộc khách nào trong app thì bỏ qua.)
void _notifyCustomer(MockOrder o) {
  final String title;
  if (o.status == OrderStatus.approved) {
    title = o.isCourt ? 'Đơn đặt sân đã được duyệt' : 'Đăng ký giải đã được xác nhận';
  } else if (o.rejected) {
    title = o.isCourt ? 'Đơn đặt sân bị từ chối' : 'Đăng ký giải bị từ chối';
  } else {
    title = o.isCourt ? 'Đơn đặt sân đã bị hủy' : 'Đăng ký giải đã bị hủy';
  }
  final body = o.isCourt
      ? '${o.title}, Sân ${o.court}, ${o.dateText}, ${o.timeText}'
      : '${o.title}, ngày thi đấu ${formatDate(o.tournament!.date)}';
  MockData.notifyOrderOwner(o, title, body);
}

void approveOrder(BuildContext context, MockOrder o) {
  if (o.status != OrderStatus.pending) return;
  o.status = OrderStatus.approved;
  _notifyCustomer(o);
  MockData.notifyAdmin();
  showAppToast(context, 'Đã duyệt đơn ${o.code}');
}

Future<void> rejectOrder(BuildContext context, MockOrder o) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Từ chối đơn này?',
    message: 'Đơn ${o.code} của ${o.customerName} chuyển sang Đã hủy, khách nhận thông báo bị từ chối. '
        '${o.isCourt ? 'Khung giờ' : 'Suất'} được mở lại cho khách khác.',
    confirmText: 'Từ chối',
  );
  if (!ok || !context.mounted) return;
  o
    ..status = OrderStatus.cancelled
    ..rejected = true;
  if (!o.isCourt) o.tournament!.left++;
  _notifyCustomer(o);
  MockData.notifyAdmin();
  showAppToast(context, 'Đã từ chối đơn ${o.code}');
}

Future<void> cancelOrder(BuildContext context, MockOrder o) async {
  final ok = await showConfirmDialog(
    context,
    title: 'Hủy đơn đã duyệt?',
    message: 'Đơn ${o.code} của ${o.customerName} sẽ bị hủy, ${o.isCourt ? 'khung giờ' : 'suất'} được mở lại. '
        'App không hoàn tiền tự động, nếu khách đã chuyển khoản bạn liên hệ khách trực tiếp.',
    confirmText: 'Hủy đơn',
  );
  if (!ok || !context.mounted) return;
  o
    ..status = OrderStatus.cancelled
    ..rejected = false;
  if (!o.isCourt) o.tournament!.left++;
  _notifyCustomer(o);
  MockData.notifyAdmin();
  showAppToast(context, 'Đã hủy đơn ${o.code}');
}

/// Thẻ đơn bên Admin (Trang chủ admin, Đơn đặt)
class AdminOrderCard extends StatelessWidget {
  const AdminOrderCard({super.key, required this.order});
  final MockOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final kind = o.isCourt ? 'Đặt sân · ${o.modeText}' : 'Giải đấu · ${o.sport.label}';
    final l1 = o.isCourt ? '${o.customerName} · Sân ${o.court}' : o.customerName;
    final l2 = o.isCourt
        ? (o.isFixed
            ? '${formatDayMonth(o.start)} → ${formatDate(o.end)} · ${o.weekdaysText}'
            : '${formatDate(o.start)} · ${timeRangesText(o.slots, sep: ' – ')}')
        : formatDate(o.tournament!.date);

    return AppCard(
      radius: 14,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrderDetailScreen(order: o))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(kind, style: const TextStyle(fontSize: 11.5, color: AppColors.muted))),
              StatusBadge(status: o.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(o.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          MetaLine(icon: Icons.person_outline, text: l1),
          MetaLine(icon: Icons.schedule, text: l2),
          if (o.status == OrderStatus.pending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: SmallButton(label: 'Từ chối', danger: true, onPressed: () => rejectOrder(context, o))),
                const SizedBox(width: 8),
                Expanded(child: SmallButton(label: 'Duyệt', onPressed: () => approveOrder(context, o))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}