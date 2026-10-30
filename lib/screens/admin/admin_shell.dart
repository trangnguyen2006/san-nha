import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import 'admin_account_screen.dart';
import 'home/admin_home_screen.dart';
import 'orders/admin_orders_screen.dart';
import 'admin_tournaments_screen.dart';
import 'admin_venues_screen.dart';

/// Khung app Admin: 5 tab. Tab Đơn đặt có số đơn chờ duyệt.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      AdminHomeScreen(onOpenAccount: () => setState(() => _index = 4)),
      const AdminOrdersScreen(),
      const AdminVenuesScreen(),
      const AdminTournamentsScreen(),
      const AdminAccountScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: MockData.adminRevision,
        builder: (context, _, __) {
          final pending = MockData.adminOrders.where((o) => o.status == OrderStatus.pending).length;
          return Container(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
            child: BottomNavigationBar(
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              elevation: 0,
              selectedItemColor: AppColors.darkGreen,
              unselectedItemColor: AppColors.muted,
              selectedFontSize: 10.5,
              unselectedFontSize: 10.5,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
              items: [
                const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Trang chủ'),
                BottomNavigationBarItem(
                  icon: Badge(
                    isLabelVisible: pending > 0,
                    backgroundColor: AppColors.red,
                    label: Text('$pending'),
                    child: const Icon(Icons.event_available_outlined),
                  ),
                  label: 'Đơn đặt',
                ),
                const BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Quản lý sân'),
                const BottomNavigationBarItem(icon: Icon(Icons.emoji_events_outlined), activeIcon: Icon(Icons.emoji_events), label: 'Giải đấu'),
                const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Tài khoản'),
              ],
            ),
          );
        },
      ),
    );
  }
}