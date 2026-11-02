import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/tournament.dart';
import '../../models/venue.dart';
import '../../services/api_client.dart';
import '../../services/booking_service.dart';
import '../../services/tournament_service.dart';
import '../../services/venue_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/badges.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../user/tournament/tournament_adapter.dart';
import '../user/tournament/tournament_detail_screen.dart';
import 'admin_tournament_form_screen.dart';
import 'orders/admin_orders_screen.dart';

/// Module D (Trang) – Chi tiết giải (admin): tải lại giải và số đơn đăng ký thật.
class AdminTournamentDetailScreen extends StatefulWidget {
  const AdminTournamentDetailScreen({
    super.key,
    required this.tournament,
    this.venue,
  });
  final Tournament tournament;
  final Venue? venue; // sân tổ chức (null = chưa rõ)

  @override
  State<AdminTournamentDetailScreen> createState() =>
      _AdminTournamentDetailScreenState();
}

class _AdminTournamentDetailScreenState
    extends State<AdminTournamentDetailScreen> {
  late Tournament _t = widget.tournament;
  late Venue? _venue = widget.venue;

  /// null = chưa đếm xong
  int? _regs;
  int _pendingRegs = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    // 1. Giải mới nhất (số suất còn lại, trạng thái)
    try {
      final fresh = await TournamentService().getOne(_t.id);
      if (mounted) setState(() => _t = fresh);
      // Vừa sửa giải sang sân khác thì tải lại sân tổ chức
      if (fresh.venueId != _venue?.id) {
        final v = await VenueService().getOne(fresh.venueId);
        if (mounted) setState(() => _venue = v);
      }
    } catch (e) {
      if (mounted) {
        showAppToast(
          context,
          e is ApiException ? e.message : 'Không tải lại được thông tin giải.',
        );
      }
    }
    // 2. Đơn đăng ký của giải này
    try {
      final list = await BookingService().getAll(type: 'tournament');
      final mine = list.where((b) => b.tournamentId == _t.id).toList();
      if (!mounted) return;
      setState(() {
        _regs = mine.where((b) => !b.isCancelled).length;
        _pendingRegs = mine.where((b) => b.isPending).length;
      });
    } catch (_) {
      // không đếm được thì nút chỉ ghi "Xem đơn đăng ký"
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    return Scaffold(
      appBar: SubPageAppBar(
        title: t.name,
        actions: [
          if (t.canEdit)
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminTournamentFormScreen(tournament: t),
                ),
              ).then((_) => _load()),
              child: const Text('Sửa'),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.darkGreen,
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            TournamentHero(tournament: t, venue: _venue),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TourStateBadge(state: tourStateOf(t)),
                  ),
                  TournamentInfo(tournament: t, venue: _venue),
                  if (_regs != null)
                    IconInfoRow(
                      icon: Icons.assignment_outlined,
                      text:
                          'Đã đăng ký: $_regs đội${_pendingRegs > 0 ? ' ($_pendingRegs đơn chờ duyệt)' : ''}',
                    ),
                  const SizedBox(height: 12),
                  const NoteBox(
                    text: 'Suất được giữ ngay khi khách gửi đăng ký. Từ chối hoặc hủy đơn sẽ trả lại suất. Hết suất hoặc qua hạn đăng ký thì khách không đăng ký thêm được.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AdminOrdersScreen(
                tournamentId: t.id,
                initialType: 'tournament',
                showBack: true,
              ),
            ),
          ).then((_) => _load()),
          child: Text(
            _regs == null ? 'Xem đơn đăng ký' : 'Xem đơn đăng ký ($_regs)',
          ),
        ),
      ),
    );
  }
}
