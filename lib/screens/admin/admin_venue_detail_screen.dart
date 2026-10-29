import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/badges.dart';
import '../../widgets/cards.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../user/venue/venue_adapter.dart';
import '../user/venue/venue_photo_card.dart';
import 'admin_venue_form_screen.dart';
import 'admin_venue_store.dart';
import 'admin_venues_screen.dart';

/// Module A (Trinh) – Chi tiết sân (admin): ảnh thật, Thông tin / Bảng giá, bật/tắt nhận khách, nút Sửa sân.
class AdminVenueDetailScreen extends StatefulWidget {
  const AdminVenueDetailScreen({super.key, required this.venue});
  final MockVenue venue;

  @override
  State<AdminVenueDetailScreen> createState() => _AdminVenueDetailScreenState();
}

class _AdminVenueDetailScreenState extends State<AdminVenueDetailScreen> {
  final _store = AdminVenueStore.instance;
  int _tab = 0;
  int _slide = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        // Lấy bản mới nhất trong kho (vd. vừa sửa xong), không có thì dùng bản truyền vào
        final v = _store.byId(widget.venue.id) ?? widget.venue;
        final images = venueImagesById[v.id] ?? const <String>[];
        final count = images.isEmpty ? 4 : images.length;
        if (_slide >= count) _slide = 0;

        return Scaffold(
          appBar: SubPageAppBar(title: v.name),
          body: ListView(
            children: [
              SizedBox(
                height: 210,
                child: Stack(
                  children: [
                    PageView.builder(
                      itemCount: count,
                      onPageChanged: (i) => setState(() => _slide = i),
                      itemBuilder: (_, i) => VenuePhoto(venue: v, height: 210, index: i),
                    ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.black.withAlpha(115), borderRadius: BorderRadius.circular(10)),
                        child: Text('${_slide + 1}/$count', style: const TextStyle(color: Colors.white, fontSize: 11)),
                      ),
                    ),
                  ],
                ),
              ),
              TwoTabs(labels: const ['Thông tin', 'Bảng giá'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: _tab == 0
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.name, style: AppStyles.title),
                          const SizedBox(height: 6),
                          SportTag(sport: v.sport, large: true),
                          IconInfoRow(icon: Icons.location_on_outlined, text: v.address),
                          IconInfoRow(icon: Icons.phone_outlined, text: v.phone),
                          IconInfoRow(icon: Icons.schedule, text: 'Mở cửa ${v.openTime} – ${v.closeTime}, hằng ngày'),
                          IconInfoRow(icon: Icons.grid_view, text: '${v.courts} sân con'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Text(v.accepting ? 'Đang nhận khách' : 'Tạm ngưng nhận khách',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              ),
                              AcceptingSwitch(venue: v, showLabel: false),
                            ],
                          ),
                          const Text(
                            'Khi tạm ngưng, khách vẫn thấy sân với nhãn “Tạm ngưng nhận khách” nhưng không bấm Đặt lịch được. Đơn đã có không bị ảnh hưởng.',
                            style: AppStyles.muted,
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...priceRowsOf(v),
                          const SizedBox(height: 12),
                          const Text('Bấm Sửa sân để đổi giá. Khách thấy đúng bảng giá này khi đặt sân.', style: AppStyles.muted),
                        ],
                      ),
              ),
            ],
          ),
          bottomNavigationBar: BottomBar(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminVenueFormScreen(venue: v))),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Sửa sân'),
            ),
          ),
        );
      },
    );
  }
}