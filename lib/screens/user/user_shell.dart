import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'account/account_screen.dart';
import 'home/home_screen.dart';
import 'map/map_screen.dart';
import 'tournament/tournament_list_screen.dart';

/// Khung app khách: thanh tab dưới 4 mục (Trinh phụ trách điều hướng).
class UserShell extends StatefulWidget {
  const UserShell({super.key, this.initialTab = 0});
  final int initialTab;

  /// Chuyển tab từ màn con: UserShell.switchTab(context, 2);
  static void switchTab(BuildContext context, int index) {
    context.findAncestorStateOfType<UserShellState>()?.setTab(index);
  }

  @override
  State<UserShell> createState() => UserShellState();
}

class UserShellState extends State<UserShell> {
  late int _index = widget.initialTab;

  void setTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    // Không để const: để tab Tài khoản / Trang chủ vẽ lại khi đăng nhập xong.
    final pages = <Widget>[
      HomeScreen(),
      MapScreen(active: _index == 1),
      TournamentListScreen(),
      AccountScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: setTab,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: AppColors.darkGreen,
          unselectedItemColor: AppColors.muted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Trang chủ'),
            BottomNavigationBarItem(icon: Icon(Icons.location_on_outlined), activeIcon: Icon(Icons.location_on), label: 'Bản đồ'),
            BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), activeIcon: Icon(Icons.emoji_events), label: 'Giải đấu'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Tài khoản'),
          ],
        ),
      ),
    );
  }
}