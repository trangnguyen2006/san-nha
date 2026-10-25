import 'package:flutter/material.dart';

import '../../core/dates.dart';
import '../../models/tournament.dart';
import '../../services/tournament_service.dart';

/// Màn thử: danh sách giải đọc từ Firestore.
class TournamentListPage extends StatelessWidget {
  const TournamentListPage({super.key});

  static final _service = TournamentService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giải đấu')),
      body: StreamBuilder<List<Tournament>>(
        stream: _service.watchUpcoming(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Chưa có giải nào.'));
          }
          final now = DateTime.now();
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = list[i];
              return ListTile(
                title: Text(t.name),
                subtitle: Text(
                  'Thi đấu ${showDay(t.date)} · Hạn đăng ký ${showDay(t.deadline)}\n'
                  'Còn ${t.left}/${t.slots} suất · ${t.statusOn(now).label}',
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
