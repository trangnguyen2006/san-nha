import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/tournament.dart';
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/tournament_service.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../venue/venue_photo_card.dart';
import 'tournament_adapter.dart';
import 'tournament_detail_screen.dart';

/// Module B (Trang) – Danh sách giải đấu lấy từ API, lọc theo môn.
class TournamentListScreen extends StatefulWidget {
  const TournamentListScreen({super.key});

  @override
  State<TournamentListScreen> createState() => _TournamentListScreenState();
}

class _TournamentListScreenState extends State<TournamentListScreen> {
  Sport? _sport;
  List<MockTournament> _all = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Không tải lúc đang build: đợi khung hình đầu vẽ xong.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = _all.isEmpty;
      _error = null;
    });
    try {
      final results = await Future.wait([
        TournamentService().getUpcoming(),
        VenueService().getAll(),
      ]);
      syncMockVenues(results[1] as List<Venue>);
      final list = syncMockTournaments(results[0] as List<Tournament>);
      if (!mounted) return;
      setState(() {
        _all = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException
            ? e.message
            : 'Không tải được danh sách giải.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const GreenTitleHeader(
            title: 'Giải đấu',
            subtitle: 'Tìm giải theo bộ môn và đăng ký ngay trên app',
          ),
          SportFilterChips(
            selected: _sport,
            onChanged: (s) => setState(() => _sport = s),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkGreen),
      );
    }
    final list = _all.where((t) => _sport == null || t.sport == _sport).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return RefreshIndicator(
      color: AppColors.darkGreen,
      onRefresh: _load,
      child: _error != null
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyView(message: _error!),
                Center(
                  child: SmallButton(label: 'Thử lại', onPressed: _load),
                ),
              ],
            )
          : list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyView(
                  message:
                      'Chưa có giải ${_sport == null ? '' : '${_sport!.label.toLowerCase()} '}nào đang mở đăng ký.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => TournamentCard(
                tournament: list[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TournamentDetailScreen(tournament: list[i]),
                  ),
                ).then((_) => _load()),
              ),
            ),
    );
  }
}

/// Thẻ giải đấu (dùng cả ở bên Admin, truyền footer khác vào)
class TournamentCard extends StatelessWidget {
  const TournamentCard({
    super.key,
    required this.tournament,
    required this.onTap,
    this.footerTrailing,
  });

  final MockTournament tournament;
  final VoidCallback onTap;
  final Widget? footerTrailing;

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Stack(
              children: [
                VenuePhoto(venue: t.venue, height: 116),
                Positioned(
                  top: 10,
                  left: 10,
                  child: SportTag(sport: t.sport, large: true),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: onTap,
                        child: Text(
                          t.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TourStateBadge(state: tourStateOf(t)),
                  ],
                ),
                MetaLine(
                  icon: Icons.calendar_month_outlined,
                  text: '${formatDate(t.date)} tại ${t.venue.name}',
                ),
                MetaLine(
                  icon: Icons.flag_outlined,
                  text: 'Hạn đăng ký ${formatDate(t.deadline)}',
                ),
                MetaLine(
                  icon: Icons.emoji_events_outlined,
                  text:
                      'Giải thưởng ${t.prize}, lệ phí ${formatMoney(t.fee)}/đội',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(fontSize: 12),
                        children: [
                          const TextSpan(text: 'Còn '),
                          TextSpan(
                            text: '${t.left}/${t.slots}',
                            style: AppStyles.price,
                          ),
                          const TextSpan(text: ' suất'),
                        ],
                      ),
                    ),
                    const Spacer(),
                    footerTrailing ??
                        SmallButton(label: 'Xem chi tiết', onPressed: onTap),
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
