import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/booking.dart';
import '../../../services/booking_service.dart';
import '../../../services/tournament_service.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/payment_badge.dart';
import '../../../widgets/state_views.dart';
import '../payment/order_draft.dart';
import '../user_shell.dart';
import '../venue/venue_adapter.dart';
import 'receipt_screen.dart';

/// Môn của từng sân / giải (Booking không lưu môn). Lỗi thì bỏ qua, chỉ mất nhãn môn.
Future<Map<String, Sport>> loadSports() async {
  try {
    final venues = VenueService().getAll();
    final tours = TournamentService().getAll();
    return {
      for (final v in await venues) v.id: sportFromCode(v.sport),
      for (final t in await tours) t.id: sportFromCode(t.sport),
    };
  } catch (_) {
    return {};
  }
}

Sport? sportOf(Booking b, Map<String, Sport> sports) => sports[b.isCourt ? b.venueId : b.tournamentId];

/// Module C (Bảo) – Hoạt động của tôi: tab Sân / Giải đấu, lấy từ BookingService.getMine().
class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key, this.initialType = OrderType.court});
  final OrderType initialType;

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  final _service = BookingService();
  late OrderType _type = widget.initialType;

  List<Booking>? _list;
  Map<String, Sport> _sports = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
    loadSports().then((s) {
      if (mounted) setState(() => _sports = s);
    });
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final list = await _service.getMine();
      if (mounted) setState(() => _list = list);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _list ?? const <Booking>[];
    final isCourt = _type == OrderType.court;
    final list = all.where((b) => b.isCourt == isCourt).toList();
    final nCourt = all.where((b) => b.isCourt).length;
    final nTour = all.length - nCourt;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Hoạt động của tôi'),
      body: Column(
        children: [
          ChipRow(
            labels: ['Sân ($nCourt)', 'Giải đấu ($nTour)'],
            index: isCourt ? 0 : 1,
            onChanged: (i) => setState(() => _type = i == 0 ? OrderType.court : OrderType.tournament),
          ),
          Expanded(child: _body(list, isCourt)),
        ],
      ),
    );
  }

  Widget _body(List<Booking> list, bool isCourt) {
    if (_error != null && _list == null) return ErrorView(message: _error!, onRetry: _load);
    if (_list == null) return const LoadingView();
    if (list.isEmpty) {
      return EmptyView(
        message: isCourt ? 'Bạn chưa đặt sân nào.' : 'Bạn chưa đăng ký giải nào.',
        actionText: isCourt ? 'Tìm sân' : 'Xem giải đấu',
        onAction: () => Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => UserShell(initialTab: isCourt ? 0 : 2)),
          (_) => false,
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _item(list[i]),
      ),
    );
  }

  Widget _item(Booking b) {
    final sport = sportOf(b, _sports);
    final title = (b.isCourt ? b.venueName : b.tournamentName) ?? '';
    return AppCard(
      padding: const EdgeInsets.all(12),
      // Quay lại từ Biên lai: tải lại để thấy trạng thái mới nhất.
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(booking: b))).then((_) => _load()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sport != null) ...[
                Padding(padding: const EdgeInsets.only(top: 2), child: SportTag(sport: sport, short: true)),
                const SizedBox(width: 8),
              ],
              Expanded(child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))),
              const SizedBox(width: 8),
              BookingStatusBadge(booking: b),
            ],
          ),
          const SizedBox(height: 4),
          Text(b.isCourt ? scheduleOf(b) : 'Mã đăng ký ${b.code}', style: AppStyles.muted),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(b.payLabel, style: const TextStyle(fontSize: 12, color: AppColors.darkGreen, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              PaymentBadge(booking: b),
            ],
          ),
        ],
      ),
    );
  }
}
