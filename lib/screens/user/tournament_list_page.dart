import 'package:flutter/material.dart';

import '../../models/tournament.dart';
import '../../services/tournament_service.dart';

/// Màn thử: danh sách giải lấy từ API.
class TournamentListPage extends StatefulWidget {
  const TournamentListPage({super.key});

  @override
  State<TournamentListPage> createState() => _TournamentListPageState();
}

class _TournamentListPageState extends State<TournamentListPage> {
  late final Future<List<Tournament>> _future = TournamentService()
      .getUpcoming();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giải đấu')),
      body: FutureBuilder<List<Tournament>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Chưa có giải nào.'));
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final t = list[i];
              return ListTile(
                title: Text(t.name),
                subtitle: Text(
                  'Thi đấu ${t.dateText} · Hạn đăng ký ${t.deadlineText}\n'
                  'Còn ${t.left}/${t.slots} suất · ${t.status.label}',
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
