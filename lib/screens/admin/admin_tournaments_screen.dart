import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart' show Sport, SportInfo, TourState;
import '../../models/tournament.dart';
import '../../models/venue.dart';
import '../../services/api_client.dart';
import '../../services/booking_service.dart';
import '../../services/tournament_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import '../user/tournament/tournament_adapter.dart';
import '../user/tournament/tournament_list_screen.dart';
import 'orders/admin_orders_screen.dart';
import 'admin_tournament_detail_screen.dart';
import 'admin_tournament_form_screen.dart';

/// Module D (Trang) – Giải đấu (admin): giải thật từ API, lọc môn, tạo giải, xem đơn chờ duyệt.
class AdminTournamentsScreen extends StatefulWidget {
  const AdminTournamentsScreen({super.key, this.showBack = false});
  final bool showBack;

  @override
  State<AdminTournamentsScreen> createState() => _AdminTournamentsScreenState();
}

class _AdminTournamentsScreenState extends State<AdminTournamentsScreen> {
  Sport? _sport;

  /// null = đang tải lần đầu
  List<Tournament>? _list;

  /// Sân tổ chức theo id.
  Map<String, Venue> _venues = {};

  /// Số đơn đăng ký đang chờ duyệt của từng giải.
  Map<String, int> _pending = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final venuesFuture = loadVenueMap().catchError((_) => _venues);
    try {
      final list = await TournamentService().getAll();
      final venues = await venuesFuture;
      final pending = await _loadPending();
      if (!mounted) return;
      setState(() {
        _list = list;
        _venues = venues;
        _pending = pending;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException
          ? e.message
          : 'Không tải được danh sách giải.';
      if (_list == null) {
        setState(() => _error = msg);
      } else {
        showAppToast(context, msg);
      }
    }
  }

  /// Đếm đơn đăng ký giải đang chờ duyệt (lỗi thì giữ số cũ).
  Future<Map<String, int>> _loadPending() async {
    try {
      final list = await BookingService().getAll(
        status: 'pending',
        type: 'tournament',
      );
      final m = <String, int>{};
      for (final b in list) {
        final id = b.tournamentId;
        if (id != null) m[id] = (m[id] ?? 0) + 1;
      }
      return m;
    } catch (_) {
      return _pending;
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  /// Mở màn con, quay về thì tải lại.
  void _open(Widget page) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => page),
  ).then((_) => _load());

  @override
  Widget build(BuildContext context) {
    final all = _list ?? const <Tournament>[];
    final list = all.where((t) => _sport == null || sportOf(t) == _sport).toList()
      ..sort((a, b) {
        final p =
            (tourStateOf(a) == TourState.past ? 1 : 0) -
            (tourStateOf(b) == TourState.past ? 1 : 0);
        return p != 0 ? p : a.date.compareTo(b.date);
      });
    return Scaffold(
      body: Column(
        children: [
          GreenTitleHeader(
            title: 'Giải đấu',
            subtitle: _list == null
                ? 'Đang tải...'
                : '${all.length} giải đang quản lý',
            showBack: widget.showBack,
            action: HeaderActionButton(
              label: 'Tạo giải',
              onPressed: () => _open(const AdminTournamentFormScreen()),
            ),
          ),
          SportFilterChips(
            selected: _sport,
            onChanged: (s) => setState(() => _sport = s),
            counts: (s) => all.where((t) => s == null || sportOf(t) == s).length,
          ),
          Expanded(child: _body(list)),
        ],
      ),
    );
  }

  Widget _body(List<Tournament> list) {
    if (_list == null && _error == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkGreen),
      );
    }
    if (_list == null) {
      return ListView(
        children: [
          EmptyView(message: _error!),
          Center(
            child: SmallButton(label: 'Thử lại', onPressed: _retry),
          ),
        ],
      );
    }
    return RefreshIndicator(
      color: AppColors.darkGreen,
      onRefresh: _load,
      child: list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyView(
                  message:
                      'Chưa có giải ${_sport?.label.toLowerCase() ?? ''} nào. Bấm Tạo giải để thêm.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                final t = list[i];
                final pending = _pending[t.id] ?? 0;
                final v = _venues[t.venueId];
                return TournamentCard(
                  tournament: t,
                  venue: v,
                  onTap: () => _open(
                    AdminTournamentDetailScreen(tournament: t, venue: v),
                  ),
                  footerTrailing: pending == 0
                      ? const SizedBox.shrink()
                      : OutlinedButton(
                          onPressed: () => _open(
                            AdminOrdersScreen(
                              tournamentId: t.id, initialType: 'tournament', initialStatus: 'pending',
                              showBack: true,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.amber,
                            side: const BorderSide(
                              color: AppColors.amberBorder,
                            ),
                            minimumSize: const Size(0, 38),
                            textStyle: AppText.button(size: 12),
                          ),
                          child: Text('$pending đơn chờ duyệt'),
                        ),
                );
              },
            ),
    );
  }
}
