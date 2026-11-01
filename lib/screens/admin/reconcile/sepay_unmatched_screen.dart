import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/payment_service.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../orders/admin_order_detail_screen.dart';

/// Module D (Công) – Giao dịch SePay không khớp: tiền vào mà không gắn được đơn
/// (không có mã, sai mã, chuyển vào đơn đã hủy...). Chỉ để xem, admin tự liên hệ hoàn tiền.
class SepayUnmatchedScreen extends StatefulWidget {
  const SepayUnmatchedScreen({super.key});

  @override
  State<SepayUnmatchedScreen> createState() => _SepayUnmatchedScreenState();
}

class _SepayUnmatchedScreenState extends State<SepayUnmatchedScreen> {
  late Future<List<SepayTransaction>> _future = PaymentService().getSepayUnmatched();

  Future<void> _reload() async {
    final f = PaymentService().getSepayUnmatched();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {} // lỗi đã hiện bằng ErrorView
  }

  /// "2026-10-31 09:15:00" -> "31/10/2026 09:15"; không đọc được thì giữ nguyên.
  static String _time(String s) {
    final d = DateTime.tryParse(s);
    return d == null ? s : '${formatDate(d)} ${formatHourMinute(d)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Giao dịch SePay không khớp'),
      body: FutureBuilder<List<SepayTransaction>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && !snap.hasData) return const LoadingView();
          if (snap.hasError) {
            final e = snap.error;
            return ErrorView(message: e is ApiException ? e.message : '$e', onRetry: _reload);
          }
          final list = snap.data ?? const [];
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const NoteBox(text: 'Tiền đã vào tài khoản nhưng không gắn được đơn nào. Liên hệ khách để hoàn tiền hoặc xử lý tay.'),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const EmptyView(icon: Icons.check_circle_outline, message: 'Không có giao dịch nào bị lệch.')
                else
                  for (final t in list) ...[_row(t), const SizedBox(height: 10)],
              ],
            ),
          );
        },
      ),
    );
  }

  /// Dòng có đơn (chuyển vào đơn đã hủy, trả trùng...) bấm vào xem chi tiết đơn
  /// để biết tên, SĐT khách mà liên hệ hoàn tiền. Không có đơn thì chỉ xem.
  Widget _row(SepayTransaction t) {
    final id = t.bookingId;
    return AppCard(
      onTap: id == null ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrderDetailScreen.byId(id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.code ?? 'Không có mã đơn', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
              Text(formatMoney(t.amount), style: AppStyles.price.copyWith(fontSize: 15)),
            ],
          ),
          MetaLine(icon: Icons.notes, text: t.content.isEmpty ? 'Không có nội dung' : t.content),
          MetaLine(icon: Icons.account_balance_outlined, text: t.gateway.isEmpty ? '–' : t.gateway),
          MetaLine(icon: Icons.schedule, text: _time(t.transactionDate)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text(t.resultLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.red))),
              if (id != null) const Text('Xem đơn ›', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.darkGreen)),
            ],
          ),
        ],
      ),
    );
  }
}
