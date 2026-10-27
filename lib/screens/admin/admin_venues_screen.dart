import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../mock/mock_data.dart';
import '../../widgets/badges.dart';
import '../../widgets/cards.dart';
import '../../widgets/filter_chips.dart';
import '../../widgets/form_widgets.dart';
import '../../widgets/headers.dart';
import '../../widgets/state_views.dart';
import 'admin_venue_detail_screen.dart';
import 'admin_venue_form_screen.dart';

/// Module D (Trang) – Quản lý sân: tìm, lọc, bật/tắt nhận khách, thêm sân.
class AdminVenuesScreen extends StatefulWidget {
  const AdminVenuesScreen({super.key, this.showBack = false});
  final bool showBack;

  @override
  State<AdminVenuesScreen> createState() => _AdminVenuesScreenState();
}

class _AdminVenuesScreenState extends State<AdminVenuesScreen> {
  final _q = TextEditingController();
  Sport? _sport;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<int>(
        valueListenable: MockData.adminRevision,
        builder: (context, _, __) {
          final found = MockData.searchVenues(_q.text);
          final list = found.where((v) => _sport == null || v.sport == _sport).toList();
          final accepting = MockData.venues.where((v) => v.accepting).length;
          return Column(
            children: [
              GreenTitleHeader(
                title: 'Quản lý sân',
                subtitle: '${MockData.venues.length} sân, $accepting đang nhận khách',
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
              Expanded(
                child: list.isEmpty
                    ? EmptyView(message: 'Không tìm thấy sân khớp “${_q.text}”. Thử tên phường mới (sau sáp nhập), tên đường hoặc tên sân.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (_, i) => _card(list[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _card(MockVenue v) {
    void open() => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminVenueDetailScreen(venue: v)));
    return VenueCard(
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

/// Công tắc "Đang nhận khách / Tạm ngưng nhận khách"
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
          onChanged: (v) {
            venue.accepting = v; // TODO(Trang): VenueService.setAccepting(...)
            MockData.notifyAdmin();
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