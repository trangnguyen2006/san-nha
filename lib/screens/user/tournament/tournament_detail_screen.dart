import 'package:flutter/material.dart';

import '../../../core/dates.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart' show SportInfo;
import '../../../models/tournament.dart';
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/tournament_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../auth/auth_guard.dart';
import '../payment/order_draft.dart';
import '../payment/payment_screen.dart';
import '../venue/venue_adapter.dart';
import '../venue/venue_photo_card.dart';
import 'tournament_adapter.dart';

/// Module B (Trang) – Chi tiết giải: dữ liệu thật từ API, tải lại số suất mới nhất.
class TournamentDetailScreen extends StatefulWidget {
  const TournamentDetailScreen({
    super.key,
    required this.tournament,
    this.venue,
  });
  final Tournament tournament;
  final Venue? venue; // sân tổ chức (null = chưa rõ)

  @override
  State<TournamentDetailScreen> createState() => _TournamentDetailScreenState();
}

class _TournamentDetailScreenState extends State<TournamentDetailScreen> {
  late Tournament _t = widget.tournament;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Lấy số suất / trạng thái mới nhất. Lỗi thì giữ dữ liệu từ màn trước.
  Future<void> _refresh({bool manual = false}) async {
    try {
      final fresh = await TournamentService().getOne(_t.id);
      if (mounted) setState(() => _t = fresh);
    } catch (e) {
      if (manual && mounted) {
        showAppToast(
          context,
          e is ApiException ? e.message : 'Không tải lại được thông tin giải.',
        );
      }
    }
  }

  Future<void> _register() async {
    if (!await requireLogin(context)) return;
    if (!mounted) return;
    // Mã đơn do server tạo khi gửi đăng ký ở màn Thanh toán.
    final draft = OrderDraft.tournament(toPaymentTournament(_t));
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PaymentScreen.draft(draft: draft)),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final v = widget.venue;
    return Scaffold(
      appBar: SubPageAppBar(title: t.name),
      body: RefreshIndicator(
        color: AppColors.darkGreen,
        onRefresh: () => _refresh(manual: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            TournamentHero(tournament: t, venue: v),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: TournamentInfo(tournament: t, venue: v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PriceFooter(
        label: 'Lệ phí',
        amount: t.fee,
        buttonText: t.canRegister ? 'Đăng ký tham gia' : t.status.label,
        onPressed: t.canRegister ? _register : null,
      ),
    );
  }
}

/// Các dòng thông tin của giải (dùng chung với Admin).
class TournamentInfo extends StatelessWidget {
  const TournamentInfo({super.key, required this.tournament, this.venue});
  final Tournament tournament;
  final Venue? venue;

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    final v = venue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.name, style: AppStyles.title),
        IconInfoRow(
          icon: Icons.calendar_month_outlined,
          text: 'Ngày thi đấu: ${showDay(t.date)}',
        ),
        IconInfoRow(
          icon: Icons.location_on_outlined,
          text: v == null
              ? 'Chưa rõ địa điểm'
              : '${v.name}, ${v.street}, ${v.ward}',
        ),
        IconInfoRow(
          icon: Icons.emoji_events_outlined,
          text: 'Tổng giải thưởng ${t.prize}',
        ),
        IconInfoRow(icon: Icons.groups_outlined, text: 'Thể thức: ${t.format}'),
        IconInfoRow(
          icon: Icons.flag_outlined,
          text:
              'Còn ${t.left}/${t.slots} suất, hạn đăng ký ${showDay(t.deadline)}',
        ),
        IconInfoRow(
          icon: Icons.payments_outlined,
          text: 'Lệ phí ${formatMoney(t.fee)}/đội',
        ),
      ],
    );
  }
}

/// Ảnh sân tổ chức giải; chưa rõ sân thì vẽ hình sân theo môn.
class TournamentPhoto extends StatelessWidget {
  const TournamentPhoto({
    super.key,
    required this.tournament,
    required this.venue,
    required this.height,
  });
  final Tournament tournament;
  final Venue? venue;
  final double height;

  @override
  Widget build(BuildContext context) {
    final v = venue;
    return v == null
        ? CourtImage(sport: sportOf(tournament), height: height)
        : VenuePhoto(venue: toMockVenue(v), height: height);
  }
}

/// Ảnh lớn đầu trang chi tiết giải (dùng chung với Admin)
class TournamentHero extends StatelessWidget {
  const TournamentHero({super.key, required this.tournament, this.venue});
  final Tournament tournament;
  final Venue? venue;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TournamentPhoto(tournament: tournament, venue: venue, height: 190),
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
                  sportOf(tournament).label,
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
