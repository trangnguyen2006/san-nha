import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/app_dialogs.dart';
import '../../widgets/badges.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import '../user/venue/venue_photo_card.dart';
import 'admin_venue_detail_screen.dart';
import 'admin_venue_form_screen.dart';
import 'admin_venue_store.dart';

/// Module A (Trinh) – Quản lý sân: danh sách từ API, tìm, lọc, bật/tắt nhận khách, thêm sân.
class AdminVenuesScreen extends StatefulWidget {
  const AdminVenuesScreen({super.key, this.showBack = false});
  final bool showBack;

  @override
  State<AdminVenuesScreen> createState() => _AdminVenuesScreenState();
}

class _AdminVenuesScreenState extends State<AdminVenuesScreen> {
  final _q = TextEditingController();
  final _store = AdminVenueStore.instance;
  Sport? _sport;

  @override
  void initState() {
    super.initState();
    // Đợi vẽ xong khung hình đầu rồi mới tải, tránh lỗi "setState() called during build"
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _store.load();
    });
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  /// Tải lại; đã có danh sách mà lỗi thì chỉ báo, giữ danh sách cũ.
  Future<void> _reload() async {
    await _store.load();
    if (mounted && _store.error != null && _store.venues != null) {
      showAppToast(context, _store.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final all = _store.venues;
          // MockData.venues đã được đồng bộ từ API nên dùng lại hàm tìm không dấu có sẵn
          final found = all == null ? <MockVenue>[] : MockData.searchVenues(_q.text);
          final list = found.where((v) => _sport == null || v.sport == _sport).toList();
          final accepting = (all ?? const <MockVenue>[]).where((v) => v.accepting).length;
          return Column(
            children: [
              GreenTitleHeader(
                title: 'Quản lý sân',
                subtitle: all == null ? 'Đang tải danh sách sân...' : '${all.length} sân, $accepting đang nhận khách',
                showBack: widget.showBack,
                action: HeaderActionButton(
                  label: 'Thêm sân',
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminVenueFormScreen())),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: AppSearchField(
                  hint: 'Tìm theo tên sân, đường, phường',
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  trailing: _q.text.isEmpty
                      ? null
                      : IconButton(onPressed: () => setState(_q.clear), icon: const Icon(Icons.close, size: 16)),
                ),
              ),
              SportFilterChips(
                selected: _sport,
                onChanged: (s) => setState(() => _sport = s),
                counts: (s) => found.where((v) => s == null || v.sport == s).length,
              ),
              Expanded(child: _body(all, list)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(List<MockVenue>? all, List<MockVenue> list) {
    if (all == null) {
      if (_store.error == null) {
        return const Center(child: CircularProgressIndicator(color: AppColors.darkGreen));
      }
      return _ErrorBox(message: _store.error!, onRetry: _reload);
    }
    return RefreshIndicator(
      color: AppColors.darkGreen,
      onRefresh: _reload,
      child: list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyView(
                  message: all.isEmpty
                      ? 'Chưa có sân nào. Bấm “Thêm sân” để tạo sân đầu tiên.'
                      : 'Không tìm thấy sân khớp “${_q.text}”. Thử tên phường mới (sau sáp nhập), tên đường hoặc tên sân.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _card(list[i]),
            ),
    );
  }

  Widget _card(MockVenue v) {
    void open() => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminVenueDetailScreen(venue: v)));
    return VenuePhotoCard(
      venue: v,
      imageHeight: 140,
      onTap: open,
      statusBadge: v.accepting ? const AppBadge(text: 'Đang mở cửa', kind: BadgeKind.ok) : const AppBadge(text: 'Tạm ngưng', kind: BadgeKind.no),
      hoursText: 'Mở cửa ${v.openTime} – ${v.closeTime} · ${v.courts} sân con',
      footer: Row(
        children: [
          AcceptingSwitch(venue: v),
          const Spacer(),
          SmallButton(label: 'Xem chi tiết', outlined: true, onPressed: open),
        ],
      ),
    );
  }
}

/// Công tắc "Đang nhận khách / Tạm ngưng nhận khách" – lưu thật qua API.
class AcceptingSwitch extends StatelessWidget {
  const AcceptingSwitch({super.key, required this.venue, this.showLabel = true});
  final MockVenue venue;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(
          value: venue.accepting,
          activeTrackColor: AppColors.darkGreen,
          inactiveTrackColor: AppColors.switchOff,
          onChanged: (on) async {
            try {
              await AdminVenueStore.instance.setAccepting(venue, on);
              if (context.mounted) {
                showAppToast(context, on ? 'Sân đã mở nhận khách' : 'Sân đã tạm ngưng nhận khách');
              }
            } catch (e) {
              if (context.mounted) showAppToast(context, AdminVenueStore.messageOf(e));
            }
          },
        ),
        if (showLabel)
          Text(
            venue.accepting ? 'Đang nhận khách' : 'Tạm ngưng nhận khách',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: venue.accepting ? AppColors.darkGreen : AppColors.muted),
          ),
      ],
    );
  }
}

/// Màn lỗi khi tải lần đầu thất bại.
class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 40, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}