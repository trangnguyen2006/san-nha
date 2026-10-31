import 'package:flutter/material.dart';

import '../../../core/dates.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart' show Sport, SportInfo;
import '../../../models/tournament.dart';
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/tournament_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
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
  List<Tournament> _all = [];

  /// Sân tổ chức theo id (lỗi tải sân thì giải vẫn hiện, ghi "chưa rõ địa điểm").
  Map<String, Venue> _venues = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Không tải lúc đang build: đợi khung hình đầu vẽ xong.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = _all.isEmpty;
      _error = null;
    });
    final venuesFuture = loadVenueMap().catchError((_) => _venues);
    try {
      final list = await TournamentService().getUpcoming();
      final venues = await venuesFuture;
      if (!mounted) return;
      setState(() {
        _all = list;
        _venues = venues;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException
          ? e.message
          : 'Không tải được danh sách giải.';
      if (_all.isEmpty) {
        setState(() {
          _error = msg; // chưa có dữ liệu -> hiện màn lỗi
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        showAppToast(context, msg); // đã có dữ liệu -> giữ danh sách cũ
      }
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
    final list =
        _all.where((t) => _sport == null || sportOf(t) == _sport).toList()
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
                      'Chưa có giải ${_sport == null ? '' : '${_sport!.label.toLowerCase()} '}nào sắp diễn ra.',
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
                final v = _venues[t.venueId];
                return TournamentCard(
                  tournament: t,
                  venue: v,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TournamentDetailScreen(tournament: t, venue: v),
                    ),
                  ).then((_) => _load()),
                );
              },
            ),
    );
  }
}

/// Thẻ giải đấu (dùng cả ở bên Admin, truyền footer khác vào)
class TournamentCard extends StatelessWidget {
  const TournamentCard({
    super.key,
    required this.tournament,
    required this.venue,
    required this.onTap,
    this.footerTrailing,
  });

  final Tournament tournament;
  final Venue? venue; // sân tổ chức (null = chưa rõ)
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
                TournamentPhoto(tournament: t, venue: venue, height: 116),
                Positioned(
                  top: 10,
                  left: 10,
                  child: SportTag(sport: sportOf(t), large: true),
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
                  text:
                      '${showDay(t.date)} tại ${venue?.name ?? 'địa điểm chưa rõ'}',
                ),
                MetaLine(
                  icon: Icons.flag_outlined,
                  text: 'Hạn đăng ký ${showDay(t.deadline)}',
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
