import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import 'tournament_detail_screen.dart';

/// Module B (Công) – Danh sách giải đấu, lọc theo môn.
class TournamentListScreen extends StatefulWidget {
  const TournamentListScreen({super.key});

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
  Sport? _sport;

  @override
  Widget build(BuildContext context) {
    final list = MockData.tournaments.where((t) => t.state != TourState.past && (_sport == null || t.sport == _sport)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return Scaffold(
      body: Column(
        children: [
          const GreenTitleHeader(title: 'Giải đấu', subtitle: 'Tìm giải theo bộ môn và đăng ký ngay trên app'),
          SportFilterChips(selected: _sport, onChanged: (s) => setState(() => _sport = s)),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.darkGreen,
              onRefresh: () async => setState(() {}),
              child: list.isEmpty
                  ? ListView(children: [
                      EmptyView(message: 'Chưa có giải ${_sport == null ? '' : '${_sport!.label.toLowerCase()} '}nào đang mở đăng ký.'),
                    ])
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, i) => TournamentCard(
                        tournament: list[i],
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TournamentDetailScreen(tournament: list[i])))
                            .then((_) => setState(() {})),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ giải đấu (dùng cả ở bên Admin, truyền footer khác vào)
class TournamentCard extends StatelessWidget {
  const TournamentCard({super.key, required this.tournament, required this.onTap, this.footerTrailing});

  final MockTournament tournament;
  final VoidCallback onTap;
  final Widget? footerTrailing;

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    return Container(
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Stack(children: [
              CourtImage(sport: t.sport, variant: 1, height: 116),
              Positioned(top: 10, left: 10, child: SportTag(sport: t.sport, large: true)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: GestureDetector(onTap: onTap, child: Text(t.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)))),
                    const SizedBox(width: 8),
                    TourStateBadge(state: t.state),
                  ],
                ),
                MetaLine(icon: Icons.calendar_month_outlined, text: '${formatDate(t.date)} tại ${t.venue.name}'),
                MetaLine(icon: Icons.flag_outlined, text: 'Hạn đăng ký ${formatDate(t.deadline)}'),
                MetaLine(icon: Icons.emoji_events_outlined, text: 'Giải thưởng ${t.prize}, lệ phí ${formatMoney(t.fee)}/đội'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text.rich(TextSpan(style: const TextStyle(fontSize: 12), children: [
                      const TextSpan(text: 'Còn '),
                      TextSpan(text: '${t.left}/${t.slots}', style: AppStyles.price),
                      const TextSpan(text: ' suất'),
                    ])),
                    const Spacer(),
                    footerTrailing ?? SmallButton(label: 'Xem chi tiết', onPressed: onTap),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}