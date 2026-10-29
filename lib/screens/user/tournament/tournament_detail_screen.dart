import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../auth/auth_guard.dart';
import '../payment/payment_screen.dart';
import '../venue/venue_photo_card.dart';
import 'tournament_adapter.dart';

class TournamentDetailScreen extends StatelessWidget {
  const TournamentDetailScreen({super.key, required this.tournament});
  final MockTournament tournament;

  Future<void> _register(BuildContext context) async {
    if (!await requireLogin(context)) return;
    if (!context.mounted) return;
    final order = MockOrder(
      code: MockData.newCode(),
      type: OrderType.tournament,
      customerName: MockData.user.name,
      phone: MockData.user.phone,
      tournamentId: tournament.id,
      total: tournament.fee,
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    final v = t.venue;
    final state = tourStateOf(t);
    final open = state == TourState.open;
    return Scaffold(
      appBar: SubPageAppBar(title: t.name),
      body: ListView(
        children: [
          TournamentHero(tournament: t),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.name, style: AppStyles.title),
                IconInfoRow(
                  icon: Icons.calendar_month_outlined,
                  text: 'Ngày thi đấu: ${formatDate(t.date)}',
                ),
                IconInfoRow(
                  icon: Icons.location_on_outlined,
                  text: '${v.name}, ${v.address}',
                ),
                IconInfoRow(
                  icon: Icons.emoji_events_outlined,
                  text: 'Tổng giải thưởng ${t.prize}',
                ),
                IconInfoRow(
                  icon: Icons.groups_outlined,
                  text: 'Thể thức: ${t.format}',
                ),
                IconInfoRow(
                  icon: Icons.flag_outlined,
                  text:
                      'Còn ${t.left}/${t.slots} suất, hạn đăng ký ${formatDate(t.deadline)}',
                ),
                IconInfoRow(
                  icon: Icons.payments_outlined,
                  text: 'Lệ phí ${formatMoney(t.fee)}/đội',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: PriceFooter(
        label: 'Lệ phí',
        amount: t.fee,
        buttonText: open ? 'Đăng ký tham gia' : state.label,
        onPressed: open ? () => _register(context) : null,
      ),
    );
  }
}

/// Ảnh lớn đầu trang chi tiết giải (dùng chung với Admin)
class TournamentHero extends StatelessWidget {
  const TournamentHero({super.key, required this.tournament});
  final MockTournament tournament;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        VenuePhoto(venue: tournament.venue, height: 190),
        Positioned(
          left: 16,
          bottom: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Giải đấu',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen,
                  ),
                ),
                Text(
                  tournament.sport.label,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
