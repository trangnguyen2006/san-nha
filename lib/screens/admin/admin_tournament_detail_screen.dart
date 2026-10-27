import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../user/tournament/tournament_detail_screen.dart';
import 'admin_orders_screen.dart';

/// Module D (Trang) – Chi tiết giải (admin)
class AdminTournamentDetailScreen extends StatelessWidget {
  const AdminTournamentDetailScreen({super.key, required this.tournament});
  final MockTournament tournament;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockData.adminRevision,
      builder: (context, _, __) {
        final t = tournament;
        final v = t.venue;
        final regs = MockData.adminOrders.where((o) => o.tournamentId == t.id).length;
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
                    IconInfoRow(icon: Icons.calendar_month_outlined, text: 'Ngày thi đấu: ${formatDate(t.date)}'),
                    IconInfoRow(icon: Icons.location_on_outlined, text: '${v.name}, ${v.address}'),
                    IconInfoRow(icon: Icons.emoji_events_outlined, text: 'Tổng giải thưởng ${t.prize}'),
                    IconInfoRow(icon: Icons.groups_outlined, text: 'Thể thức: ${t.format}'),
                    IconInfoRow(icon: Icons.flag_outlined, text: 'Còn ${t.left}/${t.slots} suất, hạn đăng ký ${formatDate(t.deadline)}'),
                    IconInfoRow(icon: Icons.payments_outlined, text: 'Lệ phí ${formatMoney(t.fee)}/đội'),
                    const SizedBox(height: 12),
                    const NoteBox(
                      text: 'Suất được giữ ngay khi khách gửi đăng ký. Từ chối hoặc hủy đơn sẽ trả lại suất. Hết suất hoặc qua hạn đăng ký thì khách không đăng ký thêm được.',
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomBar(
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminOrdersScreen(tournamentId: t.id, showBack: true))),
              child: Text('Xem đơn đăng ký ($regs)'),
            ),
          ),
        );
      },
    );
  }
}