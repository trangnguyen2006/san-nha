import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/court_image.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../auth/auth_guard.dart';
import '../booking/booking_screen.dart';

/// Module B (Công) – Chi tiết sân: ảnh, Thông tin / Bảng giá, nút Đặt lịch.
class VenueDetailScreen extends StatefulWidget {
  const VenueDetailScreen({super.key, required this.venue});
  final MockVenue venue;

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  final _page = PageController();
  int _slide = 0;
  int _tab = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _book() async {
    if (!await requireLogin(context)) return;
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(venue: widget.venue)));
  }

  void _showDirections() {
    final v = widget.venue;
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Chỉ đường đến sân', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close)),
                ],
              ),
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.map, borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.location_on, size: 44, color: v.sport.color),
              ),
              const SizedBox(height: 12),
              Text(v.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${v.address}, TP. Hồ Chí Minh', style: AppStyles.muted),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    // TODO(Công): dùng url_launcher mở Google Maps
                    showAppToast(context, 'Sẽ mở Google Maps khi thêm url_launcher');
                  },
                  icon: const Icon(Icons.near_me_outlined, size: 18),
                  label: const Text('Mở Google Maps chỉ đường'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.venue;
    return Scaffold(
      appBar: SubPageAppBar(title: v.name),
      body: ListView(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _page,
                  itemCount: 4,
                  onPageChanged: (i) => setState(() => _slide = i),
                  itemBuilder: (_, i) => CourtImage(sport: v.sport, variant: i, height: 220),
                ),
                Positioned(left: 8, top: 88, child: _navBtn(Icons.chevron_left, -1)),
                Positioned(right: 8, top: 88, child: _navBtn(Icons.chevron_right, 1)),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: Colors.black.withAlpha(115), borderRadius: BorderRadius.circular(10)),
                    child: Text('${_slide + 1}/4', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < 4; i++)
                        Container(
                          width: i == _slide ? 18 : 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(color: i == _slide ? Colors.white : Colors.white.withAlpha(140), borderRadius: BorderRadius.circular(4)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          TwoTabs(labels: const ['Thông tin', 'Bảng giá'], index: _tab, onChanged: (i) => setState(() => _tab = i)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: _tab == 0 ? _info(v) : Column(children: priceRowsOf(v)),
          ),
        ],
      ),
      bottomNavigationBar: PriceFooter(
        label: 'Giá từ',
        amount: v.priceWeekday,
        suffix: '/giờ',
        buttonText: v.accepting ? 'Đặt lịch' : 'Tạm ngưng',
        onPressed: v.accepting ? _book : null,
      ),
    );
  }

  Widget _navBtn(IconData icon, int dir) {
    return Material(
      color: Colors.white.withAlpha(220),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          final next = (_slide + dir) % 4;
          _page.animateToPage(next < 0 ? 3 : next, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        },
        child: SizedBox(width: 36, height: 36, child: Icon(icon, color: AppColors.text)),
      ),
    );
  }

  Widget _info(MockVenue v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v.name, style: AppStyles.title),
        const SizedBox(height: 6),
        SportTag(sport: v.sport, large: true),
        if (!v.accepting) ...[
          const SizedBox(height: 10),
          NoteBox(kind: NoteKind.warn, text: 'Sân đang tạm ngưng nhận khách nên chưa đặt lịch được. Gọi ${v.phone} để hỏi ngày mở lại.'),
        ],
        IconInfoRow(icon: Icons.location_on_outlined, text: v.address, subtitle: 'Bấm để xem chỉ đường', onTap: _showDirections),
        IconInfoRow(icon: Icons.phone_outlined, text: v.phone, onTap: () => showAppToast(context, 'Gọi ${v.phone}')),
        IconInfoRow(icon: Icons.schedule, text: 'Mở cửa ${v.openTime} – ${v.closeTime}, hằng ngày'),
        IconInfoRow(icon: Icons.grid_view, text: '${v.courts} sân'),
      ],
    );
  }
}