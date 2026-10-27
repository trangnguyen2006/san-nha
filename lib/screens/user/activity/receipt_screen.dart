import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/order_summary_card.dart';

/// Module C (Bảo) – Biên lai: 3 trạng thái Chờ duyệt / Đã duyệt / Đã hủy.
class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({super.key, required this.order});
  final MockOrder order;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final ok = o.status == OrderStatus.approved;
    final no = o.status == OrderStatus.cancelled;
    final phone = o.isCourt ? o.venue!.phone : o.tournament!.venue.phone;
    final head = ok
        ? (o.isCourt ? 'Đã được duyệt' : 'Đã được xác nhận')
        : no
            ? (o.rejected ? (o.isCourt ? 'Đơn bị từ chối' : 'Đăng ký bị từ chối') : (o.isCourt ? 'Đơn đã bị hủy' : 'Đăng ký đã bị hủy'))
            : 'Đang chờ duyệt';

    return Scaffold(
      appBar: const SubPageAppBar(title: 'Biên lai'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: StatusCircle(kind: kindOfStatus(o.status), icon: iconOfStatus(o.status))),
          const SizedBox(height: 10),
          Text(head, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(o.payByTransfer ? 'Chuyển khoản' : 'Thanh toán trực tiếp khi đến', textAlign: TextAlign.center, style: AppStyles.muted),
          const SizedBox(height: 14),
          OrderSummaryCard(order: o),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                KeyValueRow(label: 'Trạng thái', value: o.status.label),
                KeyValueRow(label: 'Hình thức', value: o.payByTransfer ? 'Chuyển khoản' : 'Trực tiếp'),
                KeyValueRow(label: o.isCourt ? 'Mã đặt chỗ' : 'Mã đăng ký', value: o.code),
                KeyValueRow(label: 'Thời gian tạo', value: '${formatDate(o.created)} ${formatHourMinute(o.created)}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (no)
            NoteBox(
              kind: NoteKind.bad,
              text: '${o.rejected ? 'Chủ sân đã từ chối đơn này.' : 'Chủ sân đã hủy đơn này.'} '
                  '${o.payByTransfer ? 'Nếu bạn đã chuyển khoản, gọi' : 'Cần hỗ trợ, gọi'} $phone kèm mã ${o.code}.',
            )
          else if (!ok)
            NoteBox(
              kind: NoteKind.warn,
              text: o.isCourt
                  ? 'Khung giờ đang được giữ cho bạn trong lúc chờ chủ sân duyệt. Bạn sẽ nhận thông báo khi đơn được duyệt.'
                  : 'Suất đang được giữ cho bạn trong lúc chờ ban tổ chức xác nhận. Bạn sẽ nhận thông báo khi được xác nhận.',
            ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Quay lại')),
        ],
      ),
    );
  }
}