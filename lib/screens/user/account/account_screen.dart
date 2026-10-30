import 'package:flutter/material.dart';

import '../../../core/app_routes.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../services/api_client.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/menu_tile.dart';
import '../../auth/session.dart';
import '../activity/my_activity_screen.dart';
import 'change_password_screen.dart';
import 'help_screen.dart';
import 'profile_screen.dart';

/// Module A (Trinh) – Tài khoản khách.
/// Số "Sân đã đặt / Giải đấu đã đăng ký" đếm từ đơn thật trên server (GET /bookings/mine).
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  int? _nCourt; // null = đang tải
  int? _nTour;
  bool _countError = false;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  /// Đếm đơn thật của khách: đặt sân (type = court), đăng ký giải (type = tournament)
  Future<void> _loadCounts() async {
    if (!MockData.isLoggedIn) return;
    try {
      final list = asList(await ApiClient.instance.get('/bookings/mine', auth: true));
      if (!mounted) return;
      setState(() {
        _nCourt = list.where((b) => b['type'] == 'court').length;
        _nTour = list.where((b) => b['type'] == 'tournament').length;
        _countError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _countError = true);
    }
  }

  String _countText(int? n, String unit) {
    if (_countError) return 'Chưa tải được, kéo xuống để thử lại';
    if (n == null) return 'Đang tải...';
    return '$n $unit';
  }

  Future<void> _logout() async {
    final ok = await showConfirmDialog(context,
        title: 'Đăng xuất?', message: 'Bạn cần đăng nhập lại để đặt sân và xem lịch đã đặt.', confirmText: 'Đăng xuất', icon: Icons.logout);
    if (!ok || !mounted) return;
    await AuthService().signOut();
    Session.clear();
    if (!mounted) return;
    showAppToast(context, 'Đã đăng xuất');
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userShell, (_) => false);
  }

  /// Mở màn con; quay về thì vẽ lại và đếm lại (vd. vừa đặt sân, vừa đổi tên)
  void _open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) {
        if (!mounted) return;
        setState(() {});
        _loadCounts();
      });

  @override
  Widget build(BuildContext context) {
    if (!MockData.isLoggedIn) return _guest();
    final u = MockData.user;
    return Scaffold(
      appBar: const CenterTitleBar(title: 'Tài khoản'),
      body: RefreshIndicator(
        color: AppColors.darkGreen,
        onRefresh: _loadCounts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: AppColors.lightGreen, shape: BoxShape.circle),
                  child: const Icon(Icons.person_outline, color: AppColors.darkGreen, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text(u.phone, style: AppStyles.muted),
                      Text(u.email, style: AppStyles.muted),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Hoạt động của tôi', style: AppStyles.section),
            const SizedBox(height: 8),
            MenuGroup(children: [
              MenuTile(icon: Icons.grid_view, title: 'Sân đã đặt', subtitle: _countText(_nCourt, 'lượt đặt'), onTap: () => _open(const MyActivityScreen())),
              MenuTile(
                  icon: Icons.emoji_events_outlined,
                  title: 'Giải đấu đã đăng ký',
                  subtitle: _countText(_nTour, 'giải đấu'),
                  onTap: () => _open(const MyActivityScreen(initialType: OrderType.tournament))),
            ]),
            const SizedBox(height: 16),
            const Text('Tài khoản và hỗ trợ', style: AppStyles.section),
            const SizedBox(height: 8),
            MenuGroup(children: [
              MenuTile(icon: Icons.person_outline, title: 'Thông tin cơ bản', subtitle: 'Tên, số điện thoại và email', onTap: () => _open(ProfileScreen(user: u))),
              MenuTile(icon: Icons.lock_outline, title: 'Đổi mật khẩu', subtitle: 'Bảo mật tài khoản của bạn', onTap: () => _open(const ChangePasswordScreen())),
              MenuTile(icon: Icons.help_outline, title: 'Trung tâm trợ giúp', subtitle: 'Câu hỏi thường gặp và tổng đài', onTap: () => _open(const HelpScreen())),
            ]),
            const SizedBox(height: 12),
            MenuGroup(children: [MenuTile(icon: Icons.logout, title: 'Đăng xuất', danger: true, onTap: _logout)]),
          ],
        ),
      ),
    );
  }

  Widget _guest() {
    return Scaffold(
      appBar: const CenterTitleBar(title: 'Tài khoản'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 70, 24, 24),
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: AppColors.lightGreen, shape: BoxShape.circle),
              child: const Icon(Icons.person_outline, color: AppColors.darkGreen, size: 34),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Bạn chưa đăng nhập', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Đăng nhập để đặt sân, đăng ký giải và xem lịch đã đặt.', textAlign: TextAlign.center, style: AppStyles.muted),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.login), child: const Text('Đăng nhập')),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => Navigator.pushNamed(context, AppRoutes.register), child: const Text('Đăng ký tài khoản')),
        ],
      ),
    );
  }
}