import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/fake_map.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/state_views.dart';
import '../venue/venue_detail_screen.dart';

/// Module B (Công) – Bản đồ: lọc môn, tìm theo tên sân / đường / phường mới.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final Set<Sport> _off = {};
  bool _showResults = false;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _q => _ctrl.text;
  List<MockVenue> get _matches => MockData.searchVenues(_q).where((v) => !_off.contains(v.sport)).toList();

  void _submit() {
    if (_q.trim().isEmpty) return;
    MockData.recentSearches.remove(_q.trim());
    MockData.recentSearches.insert(0, _q.trim());
    _focus.unfocus();
    setState(() {
      _showResults = true;
      _selectedId = null;
    });
  }

  void _pick(MockVenue v) {
    _focus.unfocus();
    setState(() {
      _selectedId = v.id;
      _showResults = false;
    });
  }

  void _cancel() {
    _focus.unfocus();
    _ctrl.clear();
    setState(() {
      _showResults = false;
      _selectedId = null;
    });
  }

  void _openVenue(MockVenue v) => Navigator.push(context, MaterialPageRoute(builder: (_) => VenueDetailScreen(venue: v)));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final visible = _showResults ? _matches : MockData.venues.where((v) => !_off.contains(v.sport)).toList();
    final selected = _selectedId == null ? null : MockData.venueById(_selectedId!);
    final focused = _focus.hasFocus;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            bottom: _showResults ? MediaQuery.of(context).size.height * 0.42 : 0,
            child: FakeMap(venues: visible, selectedId: _selectedId, onPinTap: _pick),
          ),
          // ô tìm kiếm + chip môn
          Positioned(
            top: top + 10,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _searchBar(focused),
                if (!focused) ...[
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final sp in Sport.values) ...[
                          AppChip(
                            label: sp.label,
                            selected: false,
                            dotColor: sp.color,
                            dimmed: _off.contains(sp),
                            onTap: () => setState(() {
                              if (!_off.remove(sp)) _off.add(sp);
                            }),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ],
                if (focused) _dropdown(),
              ],
            ),
          ),
          if (!focused && selected == null && !_showResults)
            Positioned(
              right: 16,
              bottom: 20,
              child: FloatingActionButton(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.darkGreen,
                onPressed: () => showAppToast(context, 'Đang hiển thị các sân quanh vị trí của bạn'),
                child: const Icon(Icons.my_location),
              ),
            ),
          if (_showResults) Positioned(left: 0, right: 0, bottom: 0, height: MediaQuery.of(context).size.height * 0.42, child: _results()),
          if (selected != null && !focused)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: VenueCard(
                venue: selected,
                imageHeight: 100,
                onTap: () => _openVenue(selected),
                onClose: () => setState(() => _selectedId = null),
                footer: SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => _openVenue(selected), child: const Text('Xem chi tiết'))),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchBar(bool focused) {
    final active = focused || _showResults || _q.isNotEmpty;
    return Material(
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            active
                ? IconButton(onPressed: _cancel, icon: const Icon(Icons.arrow_back_ios_new, size: 18))
                : const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.location_on_outlined, color: AppColors.darkGreen)),
            Expanded(
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Tên sân / địa chỉ theo phường mới',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
              ),
            ),
            _q.isNotEmpty
                ? IconButton(onPressed: () => setState(_ctrl.clear), icon: const Icon(Icons.close, size: 18))
                : IconButton(onPressed: _submit, icon: const Icon(Icons.search, size: 18)),
          ],
        ),
      ),
    );
  }

  Widget _dropdown() {
    final children = <Widget>[];
    if (_q.trim().isEmpty) {
      children.add(_dh('Tìm kiếm gần đây'));
      for (final r in MockData.recentSearches) {
        children.add(_ditem(Icons.history, r, null, () {
          _ctrl.text = r;
          _submit();
        }));
      }
    } else if (MockData.isDistrictQuery(_q)) {
      children.add(const Padding(
        padding: EdgeInsets.all(12),
        child: NoteBox(kind: NoteKind.warn, text: 'TP.HCM không còn cấp quận, huyện từ 01/07/2025. Hãy tìm theo tên sân hoặc tên phường mới, ví dụ “Phường Tây Thạnh”.'),
      ));
    } else {
      final m = _matches;
      if (m.isEmpty) {
        children.add(EmptyView(message: 'Không tìm thấy sân nào khớp “$_q”. Thử tên sân, tên đường hoặc tên phường mới.'));
      } else {
        children.add(_dh('Sân'));
        for (final v in m.take(5)) {
          children.add(_ditem(null, v.name, v.address, () => _pick(v), dot: v.sport.color));
        }
        children.add(_ditem(Icons.search, 'Xem tất cả ${m.length} kết quả', 'Hoặc nhấn Enter', _submit, highlight: true));
      }
    }
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 380),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.symmetric(vertical: 6), children: children),
    );
  }

  Widget _results() {
    final m = _matches;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: MockData.isDistrictQuery(_q)
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: NoteBox(kind: NoteKind.warn, text: 'TP.HCM không còn cấp quận, huyện từ 01/07/2025. Hãy tìm theo tên sân hoặc tên phường mới.'),
            )
          : m.isEmpty
              ? EmptyView(message: 'Không tìm thấy sân nào khớp “$_q”. Thử tên sân, tên đường hoặc tên phường mới.')
              : ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 8),
                  children: [
                    _dh('${m.length} kết quả cho “$_q”'),
                    for (final v in m)
                      _ditem(null, v.name, '${v.address}\nTừ ${formatMoney(v.priceWeekday)}/giờ · ${v.openTime} – ${v.closeTime}', () => _pick(v),
                          dot: v.sport.color, chevron: true),
                  ],
                ),
    );
  }

  Widget _dh(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Text(t, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.muted)),
      );

  Widget _ditem(IconData? icon, String title, String? sub, VoidCallback onTap, {Color? dot, bool highlight = false, bool chevron = false}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (dot != null) SportDot(color: dot, size: 12) else Icon(icon, size: 18, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: highlight ? AppColors.darkGreen : AppColors.text)),
                  if (sub != null) Text(sub, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                ],
              ),
            ),
            if (chevron) const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}