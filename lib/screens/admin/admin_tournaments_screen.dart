import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import '../user/tournament/tournament_list_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_tournament_detail_screen.dart';
import 'admin_tournament_form_screen.dart';

/// Module D (Trang) – Giải đấu (admin): lọc môn, tạo giải, xem đơn chờ duyệt.
class AdminTournamentsScreen extends StatefulWidget {
  const AdminTournamentsScreen({super.key, this.showBack = false});
  final bool showBack;

  @override
  State<AdminTournamentsScreen> createState() => _AdminTournamentsScreenState();
}

class _AdminTournamentsScreenState extends State<AdminTournamentsScreen> {
  Sport? _sport;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: MockData.adminRevision,
        builder: (context, _, __) {
          final all = MockData.tournaments;
          final list = all.where((t) => _sport == null || t.sport == _sport).toList()
            ..sort((a, b) {
              final p = (a.state == TourState.past ? 1 : 0) - (b.state == TourState.past ? 1 : 0);
              return p != 0 ? p : a.date.compareTo(b.date);
            });
          return Column(
            children: [
              GreenTitleHeader(
                title: 'Giải đấu',
                subtitle: '${all.length} giải đang quản lý',
                showBack: widget.showBack,
                action: HeaderActionButton(
                  label: 'Tạo giải',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminTournamentFormScreen())),
                ),
              ),
              SportFilterChips(
                selected: _sport,
                onChanged: (s) => setState(() => _sport = s),
                counts: (s) => all.where((t) => s == null || t.sport == s).length,
              ),
              Expanded(
                child: list.isEmpty
                    ? EmptyView(message: 'Chưa có giải ${_sport?.label.toLowerCase() ?? ''} nào. Bấm Tạo giải để thêm.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, i) {
                          final t = list[i];
                          final pending = MockData.adminOrders.where((o) => o.tournamentId == t.id && o.status == OrderStatus.pending).length;
                          return TournamentCard(
                            tournament: t,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminTournamentDetailScreen(tournament: t))),
                            footerTrailing: pending == 0
                                ? const SizedBox.shrink()
                                : OutlinedButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => AdminOrdersScreen(tournamentId: t.id, showBack: true)),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.amber,
                                      side: const BorderSide(color: AppColors.amberBorder),
                                      minimumSize: const Size(0, 38),
                                      textStyle: AppText.button(size: 12),
                                    ),
                                    child: Text('$pending đơn chờ duyệt'),
                                  ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}