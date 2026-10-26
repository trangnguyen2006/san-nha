import 'package:flutter/material.dart';

import '../../models/venue.dart';
import '../../services/venue_service.dart';

/// Màn thử: danh sách sân lấy từ API.
class VenueListPage extends StatefulWidget {
  const VenueListPage({super.key});

  @override
  State<VenueListPage> createState() => _VenueListPageState();
}

class _VenueListPageState extends State<VenueListPage> {
  late Future<List<Venue>> _future = VenueService().getAll();

  Future<void> _reload() async {
    setState(() => _future = VenueService().getAll());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sân Nhà')),
      body: FutureBuilder<List<Venue>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('${snap.error}'));
          }
          final venues = snap.data!;
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.separated(
              itemCount: venues.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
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
            ),
          );
        },
      ),
    );
  }
}
