import 'package:flutter/material.dart';

import '../../models/venue.dart';
import '../../services/venue_service.dart';

/// Màn thử: hiện danh sách sân đọc trực tiếp từ Firestore.
class VenueListPage extends StatelessWidget {
  const VenueListPage({super.key});

  static final _service = VenueService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sân Nhà')),
      body: StreamBuilder<List<Venue>>(
        stream: _service.watchAll(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Lỗi: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final venues = snap.data!;
          if (venues.isEmpty) {
            return const Center(child: Text('Chưa có sân nào.'));
          }
          return ListView.separated(
            itemCount: venues.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final v = venues[i];
              return ListTile(
                title: Text(v.name),
                subtitle: Text(
                  '${v.street}, ${v.ward}\n'
                  'Từ ${v.prices.weekday}đ/giờ · ${v.courts} sân con',
                ),
                isThreeLine: true,
                trailing: v.accepting
                    ? null
                    : const Text(
                        'Tạm ngưng',
                        style: TextStyle(color: Colors.red),
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
