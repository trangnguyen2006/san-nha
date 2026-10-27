import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import 'admin_orders_screen.dart';
import 'widgets/admin_order_card.dart';

/// Module D (Trang) – Trang chủ Admin: doanh thu, thống kê, đơn cần duyệt.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key, this.onOpenAccount});
  final VoidCallback? onOpenAccount;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  Sport? _sport;

  void _openOrders(OrderStatus status) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrdersScreen(initialStatus: status, showBack: true)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: MockData.adminRevision,
        builder: (context, _, __) {
          final all = MockData.adminOrders;
          final approved = all.where((o) => o.status == OrderStatus.approved).toList();
          final pending = all.where((o) => o.status == OrderStatus.pending).toList();
          final revenue = approved.fold<int>(0, (a, o) => a + o.total);
          final filtered = pending.where((o) => _sport == null || o.sport == _sport).toList();
          final d = DateTime.now();

          return ListView(
            padding: EdgeInsets.zero,
            children: [
              GreenHeader(
                child: Row(
                  children: [
                    const LogoBox(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${weekdayLong(d)}, ${formatDate(d)}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                          const SizedBox(height: 8),
                          const Text.rich(TextSpan(style: TextStyle(color: Colors.white, fontSize: 14), children: [
                            TextSpan(text: 'Xin chào, '),
                            TextSpan(text: 'Admin', style: TextStyle(fontWeight: FontWeight.w700)),
                          ])),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.onOpenAccount,
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(36),
                          border: Border.all(color: Colors.white.withAlpha(180), width: 2),
                        ),
                        child: Text(initialsOf(MockData.admin.name), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(14)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Doanh thu đơn đã duyệt', style: AppStyles.muted),
                                Text(formatMoney(revenue), style: AppStyles.price.copyWith(fontSize: 20)),
                              ],
                            ),
                          ),
                          const Icon(Icons.trending_up, color: AppColors.darkGreen, size: 28),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _stat('Đã duyệt', approved.length, Icons.check_circle_outline, AppColors.darkGreen, () => _openOrders(OrderStatus.approved))),
                        const SizedBox(width: 10),
                        Expanded(child: _stat('Chưa duyệt', pending.length, Icons.schedule, AppColors.amber, () => _openOrders(OrderStatus.pending))),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(child: Text('Cần duyệt ngay', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                        if (pending.isNotEmpty)
                          TextButton(onPressed: () => _openOrders(OrderStatus.pending), child: Text('Xem tất cả (${pending.length})')),
                      ],
                    ),
                  ],
                ),
              ),
              if (pending.isEmpty)
                const EmptyView(icon: Icons.check_circle_outline, message: 'Đã duyệt hết đơn. Đơn mới sẽ hiện ở đây.')
              else ...[
                SportFilterChips(
                  selected: _sport,
                  onChanged: (s) => setState(() => _sport = s),
                  counts: (s) => pending.where((o) => s == null || o.sport == s).length,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                ),
                if (filtered.isEmpty)
                  EmptyView(message: 'Không có đơn ${_sport!.label.toLowerCase()} nào chờ duyệt.')
                else
                  for (final o in filtered)
                    Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 6), child: AdminOrderCard(order: o)),
              ],
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(String title, int n, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: AppColors.border)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Expanded(child: Text(title, style: AppStyles.muted)), Icon(icon, size: 18, color: color)]),
              Text('$n', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: color, height: 1.2)),
              const Text('đơn', style: AppStyles.muted),
            ],
          ),
        ),
      ),
    );
  }
}