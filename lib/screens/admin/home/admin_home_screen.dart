import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../models/booking.dart';
import '../../../services/api_client.dart';
import '../../../services/booking_service.dart';
import '../../../services/user_service.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../orders/admin_orders_screen.dart';
import '../reconcile/admin_reconcile_screen.dart';
import '../widgets/admin_booking_card.dart';
import '../widgets/admin_booking_labels.dart';
import '../widgets/booking_actions.dart';

/// Dữ liệu một lần tải Trang chủ admin.
class _HomeData {
  const _HomeData(this.bookings, this.sports, this.adminName);
  final List<Booking> bookings;
  final SportLookup sports;
  final String adminName;
}

/// Module D (Công) – Trang chủ Admin: doanh thu, số đơn đã duyệt / chưa duyệt,
/// danh sách đơn chờ duyệt lọc theo môn (duyệt / từ chối ngay trên thẻ).
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key, this.onOpenAccount});
  final VoidCallback? onOpenAccount;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String? _sport; // null = Tất cả
  late Future<_HomeData> _future = _fetch();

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

  static Future<_HomeData> _fetch() async {
    final bookings = BookingService().getAll().then(trackPending);
    // Môn và tên admin chỉ để hiển thị: lỗi thì bỏ qua, không chặn cả màn
    final sports = SportLookup.load().catchError((_) => SportLookup.empty);
    final me = UserService().getMe().then((u) => u?.name ?? 'Admin', onError: (_) => 'Admin');
    return _HomeData(await bookings, await sports, await me);
  }

  Future<void> _reload() async {
    final f = _fetch();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {} // lỗi đã hiện bằng ErrorView
  }

  void _openOrders(String status) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrdersScreen(initialStatus: status, showBack: true)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<_HomeData>(
        future: _future,
        builder: (context, snap) {
          final data = snap.data;
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _header(data?.adminName ?? 'Admin'),
                if (snap.connectionState == ConnectionState.waiting && data == null)
                  const Padding(padding: EdgeInsets.only(top: 80), child: LoadingView())
                else if (snap.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: ErrorView(message: snap.error is ApiException ? (snap.error as ApiException).message : '${snap.error}', onRetry: _reload),
                  )
                else
                  ..._content(data!),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(String name) {
    final d = DateTime.now();
    return GreenHeader(
      // Logo cao đúng bằng khối chữ bên cạnh (dòng ngày + lời chào)
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AspectRatio(aspectRatio: 1, child: LogoBox()),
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
            Center(
              child: GestureDetector(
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
                  child: Text(initialsOf(name), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(_HomeData data) {
    final all = data.bookings;
    final approved = all.where((b) => b.isApproved).toList();
    final pending = all.where((b) => b.isPending).toList()
      ..sort((a, b) {
        final ta = a.createdAt, tb = b.createdAt;
        return (ta == null || tb == null) ? 0 : tb.compareTo(ta);
      });
    final revenue = approved.fold<int>(0, (s, b) => s + b.total);
    final filtered = pending.where((b) => _sport == null || data.sports.of(b) == _sport).toList();

    return [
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
                Expanded(child: _stat('Đã duyệt', approved.length, Icons.check_circle_outline, AppColors.darkGreen, () => _openOrders('approved'))),
                const SizedBox(width: 10),
                Expanded(child: _stat('Chưa duyệt', pending.length, Icons.schedule, AppColors.amber, () => _openOrders('pending'))),
              ],
            ),
            const SizedBox(height: 10),
            _reconcileCard(all.where((b) => b.isPending && b.paymentStatus == 'mismatch').length),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(child: Text('Cần duyệt ngay', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                if (pending.isNotEmpty) TextButton(onPressed: () => _openOrders('pending'), child: Text('Xem tất cả (${pending.length})')),
              ],
            ),
          ],
        ),
      ),
      if (pending.isEmpty)
        const EmptyView(icon: Icons.check_circle_outline, message: 'Đã duyệt hết đơn. Đơn mới sẽ hiện ở đây.')
      else ...[
        SportCodeChips(
          selected: _sport,
          onChanged: (s) => setState(() => _sport = s),
          count: (s) => pending.where((b) => s == null || data.sports.of(b) == s).length,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        ),
        if (filtered.isEmpty)
          EmptyView(message: 'Không có đơn ${sportNames[_sport]?.toLowerCase() ?? ''} nào chờ duyệt.')
        else
          for (final b in filtered)
            Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 6), child: AdminBookingCard(key: ValueKey(b.id), booking: b)),
      ],
    ];
  }

  /// Thẻ mở màn Đối soát chuyển khoản. SePay đã tự xác nhận tiền, nên chỉ đếm
  /// đơn lệch số tiền (việc admin phải xử lý); có đơn lệch thì thẻ nổi màu cam.
  Widget _reconcileCard(int mismatch) {
    final warn = mismatch > 0;
    return Material(
      color: warn ? AppColors.amberBg : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: warn ? AppColors.amberBorder : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminReconcileScreen())),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: warn ? Colors.white : AppColors.lightGreen, borderRadius: BorderRadius.circular(10)),
                child: Icon(warn ? Icons.warning_amber_rounded : Icons.upload_file, color: warn ? AppColors.amber : AppColors.darkGreen, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Đối soát chuyển khoản', style: AppStyles.section),
                    const SizedBox(height: 2),
                    Text(
                      warn ? '$mismatch đơn lệch số tiền cần xử lý' : 'Không có đơn lệch tiền',
                      style: warn ? const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.amber) : AppStyles.muted,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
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
