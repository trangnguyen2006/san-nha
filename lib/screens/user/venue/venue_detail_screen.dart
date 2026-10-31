import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../auth/auth_guard.dart';
import '../booking/booking_screen.dart';
import 'venue_adapter.dart';
import 'venue_photo_card.dart';

/// Module B (Trang) – Chi tiết sân: ảnh, Thông tin / Bảng giá, sân con, nút Đặt lịch.
class VenueDetailScreen extends StatefulWidget {
  const VenueDetailScreen({super.key, required this.venue});
  final Venue venue; // dữ liệu thật từ API

  @override
  State<VenueDetailScreen> createState() => _VenueDetailScreenState();
}

class _VenueDetailScreenState extends State<VenueDetailScreen> {
  final _page = PageController();
  final _service = VenueService();

  /// Dữ liệu sân thật (API). Lúc đầu lấy từ màn trước, sau đó cập nhật từ API.
  late Venue _data = widget.venue;

  /// Cùng dữ liệu đó ở dạng MockVenue, chỉ để đưa vào widget chung và màn Chọn lịch.
  late MockVenue _v = toMockVenue(widget.venue);
  int _slide = 0;
  int _tab = 0;

  /// Server báo sân không còn (404): không cho đặt nữa.
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  /// Số ảnh để trượt: có ảnh thật thì đúng số ảnh, chưa có thì 4 hình vẽ.
  int get _photoCount {
    final n = _data.images.length;
    return n == 0 ? 4 : n;
  }

  /// Lấy thông tin mới nhất của sân (vd. admin vừa tạm ngưng). Lỗi thì giữ dữ liệu cũ.
  /// [manual] = người dùng kéo xuống tải lại: lỗi thì báo cho họ biết.
  Future<void> _refresh({bool manual = false}) async {
    try {
      final fresh = await _service.getOne(widget.venue.id);
      if (!mounted) return;
      setState(() {
        _data = fresh;
        _v = toMockVenue(fresh);
        _gone = false;
      });
      if (_slide >= _photoCount) {
        setState(() => _slide = 0);
        if (_page.hasClients) _page.jumpToPage(0);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.status == 404) {
        setState(() => _gone = true);
      } else if (manual) {
        showAppToast(context, e.message);
      }
    } catch (_) {
      // Lần đầu mở màn: im lặng, vẫn hiện dữ liệu từ Trang chủ truyền sang.
      if (manual && mounted) {
        showAppToast(context, 'Không tải lại được thông tin sân.');
      }
    }
  }

  Future<void> _book() async {
    if (!await requireLogin(context)) return;
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BookingScreen(venue: _v)),
    );
  }

  /// Mở Google Maps chỉ đường tới sân (ưu tiên tọa độ, không có thì dùng địa chỉ).
  Future<void> _openMaps() async {
    final lat = _data.lat, lng = _data.lng;
    final dest = (lat != null && lng != null)
        ? '$lat,$lng'
        : '${_v.address}, TP. Hồ Chí Minh';
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': dest,
    });
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) showAppToast(context, 'Không mở được Google Maps.');
  }

  void _showDirections() {
    final v = _v;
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
                  const Expanded(
                    child: Text(
                      'Chỉ đường đến sân',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.map,
                  borderRadius: BorderRadius.circular(12),
                ),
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
                    _openMaps();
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
    final v = _v;
    final count = _photoCount;
    return Scaffold(
      appBar: SubPageAppBar(title: v.name),
      body: RefreshIndicator(
        color: AppColors.darkGreen,
        onRefresh: () => _refresh(manual: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 220,
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _page,
                    itemCount: count,
                    onPageChanged: (i) => setState(() => _slide = i),
                    itemBuilder: (_, i) =>
                        VenuePhoto(venue: v, height: 220, index: i),
                  ),
                  if (count > 1) ...[
                    Positioned(
                      left: 8,
                      top: 88,
                      child: _navBtn(Icons.chevron_left, -1, count),
                    ),
                    Positioned(
                      right: 8,
                      top: 88,
                      child: _navBtn(Icons.chevron_right, 1, count),
                    ),
                  ],
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(115),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_slide + 1}/$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (count > 1)
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 0; i < count; i++)
                            Container(
                              width: i == _slide ? 18 : 7,
                              height: 7,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i == _slide
                                    ? Colors.white
                                    : Colors.white.withAlpha(140),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            TwoTabs(
              labels: const ['Thông tin', 'Bảng giá'],
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: _tab == 0 ? _info(v) : Column(children: priceRowsOf(v)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PriceFooter(
        label: 'Giá từ',
        amount: v.priceWeekday,
        suffix: '/giờ',
        buttonText: _gone
            ? 'Không còn hoạt động'
            : (v.accepting ? 'Đặt lịch' : 'Tạm ngưng'),
        onPressed: (v.accepting && !_gone) ? _book : null,
      ),
    );
  }

  Widget _navBtn(IconData icon, int dir, int count) {
    return Material(
      color: Colors.white.withAlpha(220),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          final next = (_slide + dir + count) % count;
          _page.animateToPage(
            next,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        },
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: AppColors.text),
        ),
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
        if (_gone) ...[
          const SizedBox(height: 10),
          const NoteBox(
            kind: NoteKind.warn,
            text: 'Sân này không còn trên hệ thống nên không đặt lịch được.',
          ),
        ] else if (!v.accepting) ...[
          const SizedBox(height: 10),
          NoteBox(
            kind: NoteKind.warn,
            text:
                'Sân đang tạm ngưng nhận khách nên chưa đặt lịch được. Gọi ${v.phone} để hỏi ngày mở lại.',
          ),
        ],
        InkWell(
          onTap: _showDirections,
          child: IconInfoRow(
            icon: Icons.location_on_outlined,
            text: v.address,
            subtitle: 'Bấm để xem chỉ đường',
          ),
        ),
        IconInfoRow(icon: Icons.phone_outlined, text: v.phone),
        IconInfoRow(
          icon: Icons.schedule,
          text: 'Mở cửa $venueHoursText, hằng ngày',
        ),
        IconInfoRow(icon: Icons.grid_view, text: '${v.courts} sân con'),
      ],
    );
  }
}
