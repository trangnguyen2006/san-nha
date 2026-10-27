import 'package:flutter/material.dart';

import '../../../core/app_routes.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../venue/venue_detail_screen.dart';
import 'notifications_screen.dart';

/// Module B (Công) – Trang chủ: tìm sân, lọc theo môn.
/// TODO(Công): thay MockData.searchVenues bằng VenueService, thêm
/// kéo xuống tải lại (RefreshIndicator) + LoadingView/ErrorView.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  Sport? _sport;

  @override
  Widget build(BuildContext context) {
    final list = MockData.searchVenues(_query).where((v) => _sport == null || v.sport == _sport).toList()
      ..sort((a, b) => (b.accepting ? 1 : 0) - (a.accepting ? 1 : 0));

    return Scaffold(
      body: Column(
        children: [
          _header(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: AppSearchField(hint: 'Tìm tên sân', onChanged: (v) => setState(() => _query = v)),
          ),
          SportFilterChips(selected: _sport, onChanged: (s) => setState(() => _sport = s)),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.darkGreen,
              onRefresh: () async => setState(() {}),
              child: list.isEmpty
                  ? ListView(children: [
                      EmptyView(
                        message: 'Chưa có sân ${_sport == null ? '' : '${_sport!.label.toLowerCase()} '}phù hợp. Thử bỏ bớt từ khoá hoặc chọn môn khác.',
                      ),
                    ])
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, i) => VenueCard(
                        venue: list[i],
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VenueDetailScreen(venue: list[i]))),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final unread = MockData.notifications.where((n) => !n.read).length;
    final d = DateTime.now();
    return GreenHeader(
      child: Row(
        children: [
          const LogoBox(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${weekdayLong(d)}, ${formatDate(d)}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                if (MockData.isLoggedIn)
                  Text.rich(TextSpan(style: const TextStyle(color: Colors.white, fontSize: 14), children: [
                    const TextSpan(text: 'Xin chào, '),
                    TextSpan(text: MockData.user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]))
                else
                  Row(
                    children: [
                      _headerButton('Đăng nhập', true, () => Navigator.pushNamed(context, AppRoutes.login)),
                      const SizedBox(width: 8),
                      _headerButton('Đăng ký', false, () => Navigator.pushNamed(context, AppRoutes.register)),
                    ],
                  ),
              ],
            ),
          ),
          _circleButton(
            icon: Icons.notifications_none,
            badge: unread,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())).then((_) => setState(() {})),
          ),
        ],
      ),
    );
  }

  Widget _headerButton(String text, bool filled, VoidCallback onTap) {
    return SizedBox(
      height: 34,
      child: filled
          ? ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppColors.darkGreen, minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 14), textStyle: AppText.button(size: 12)),
              child: Text(text),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white), minimumSize: const Size(0, 34), padding: const EdgeInsets.symmetric(horizontal: 14), textStyle: AppText.button(size: 12)),
              child: Text(text),
            ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap, int badge = 0}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white.withAlpha(36),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 40, height: 40, child: Icon(icon, color: Colors.white, size: 20)),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.darkGreen, width: 1.5)),
              child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}