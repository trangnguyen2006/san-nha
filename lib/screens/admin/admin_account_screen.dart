import 'package:flutter/material.dart';
import '../user/tournament/tournament_adapter.dart';

import '../../core/app_routes.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/headers.dart';
import '../../widgets/menu_tile.dart';
import '../auth/session.dart';
import '../user/account/change_password_screen.dart';
import '../user/account/profile_screen.dart';
import 'admin_tournaments_screen.dart';
import 'admin_venues_screen.dart';

/// Module A (Trinh) – Tài khoản Admin
class AdminAccountScreen extends StatefulWidget {
  const AdminAccountScreen({super.key});

  @override
  State<AdminAccountScreen> createState() => _AdminAccountScreenState();
}

class _AdminAccountScreenState extends State<AdminAccountScreen> {
  void _open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page)).then((_) => setState(() {}));

  /// Đăng xuất Firebase thật, xóa phiên, rồi về màn đăng nhập admin.
  Future<void> _logout() async {
    final ok = await showConfirmDialog(context, title: 'Đăng xuất?', message: 'Bạn sẽ quay về màn đăng nhập admin.', confirmText: 'Đăng xuất', icon: Icons.logout);
    if (!ok || !mounted) return;
    await AuthService().signOut();
    Session.clear();
    if (!mounted) return;
    showAppToast(context, 'Đã đăng xuất');
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.adminLogin, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final a = MockData.admin;
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const GreenTitleHeader(title: 'Tài khoản'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.darkGreen, shape: BoxShape.circle),
                    child: Text(initialsOf(a.name), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(a.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text(a.phone, textAlign: TextAlign.center, style: AppStyles.muted),
                const SizedBox(height: 16),
                const Text('Hoạt động quản lý', style: AppStyles.section),
                const SizedBox(height: 8),
                MenuGroup(children: [
                  MenuTile(icon: Icons.grid_view, title: 'Sân đang quản lý', subtitle: '${MockData.venues.length} sân', onTap: () => _open(const AdminVenuesScreen(showBack: true))),
                  MenuTile(
                      icon: Icons.emoji_events_outlined,
                      title: 'Giải đấu đang quản lý',
                      subtitle: '${MockData.tournaments.where((t) => tournamentStatusById.containsKey(t.id)).length} giải đấu',
                      onTap: () => _open(const AdminTournamentsScreen(showBack: true))),
                ]),
                const SizedBox(height: 16),
                const Text('Tài khoản', style: AppStyles.section),
                const SizedBox(height: 8),
                MenuGroup(children: [
                  MenuTile(icon: Icons.person_outline, title: 'Thông tin cơ bản', subtitle: 'Tên, số điện thoại và email', onTap: () => _open(ProfileScreen(user: a, emailHelper: 'Email nhận thông báo khi có đơn mới.'))),
                  MenuTile(icon: Icons.lock_outline, title: 'Đổi mật khẩu', subtitle: 'Bảo mật tài khoản của bạn', onTap: () => _open(ChangePasswordScreen(user: a))),
                ]),
                const SizedBox(height: 12),
                MenuGroup(children: [MenuTile(icon: Icons.logout, title: 'Đăng xuất', danger: true, onTap: _logout)]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}