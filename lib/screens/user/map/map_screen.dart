import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api_config.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart' show Sport, SportInfo;
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/badges.dart';
import '../../../widgets/cards.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/state_views.dart';
import '../venue/venue_adapter.dart';
import '../venue/venue_detail_screen.dart';
import '../venue/venue_photo_card.dart';
import 'recent_searches.dart';

/// Module B (Trang) – Bản đồ thật (OpenStreetMap): sân thật từ API, lọc môn,
/// tìm theo tên sân / đường / phường mới, vị trí của tôi, chỉ đường Google Maps.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.active = true});

  /// Tab Bản đồ đang mở (màn này nằm trong IndexedStack nên được tạo từ lúc mở app).
  final bool active;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _hcm = LatLng(10.7769, 106.7009); // trung tâm TP.HCM

  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  final _map = MapController();
  final Set<Sport> _off = {};
  bool _showResults = false;
  String? _selectedId;

  /// null = đang tải lần đầu
  List<Venue>? _venues;

  /// Tọa độ thật của từng sân (sân thiếu lat/lng thì không có ở đây).
  final Map<String, LatLng> _points = {};
  String? _error;
  bool _mapReady = false;
  LatLng? _me;
  bool _locating = false;
  bool _autoLocated = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _autoLocate();
    });
    RecentSearches.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(MapScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _autoLocate());
    }
  }

  /// Lần đầu mở tab Bản đồ: xin quyền và hiện vị trí của tôi.
  void _autoLocate() {
    if (!mounted || !widget.active || _autoLocated) return;
    _autoLocated = true;
    _myLocation(silent: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _map.dispose();
    super.dispose();
  }

  // ================= DỮ LIỆU =================

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final list = await VenueService().getAll();
      if (!mounted) return;
      _points.clear();
      for (final v in list) {
        if (v.lat != null && v.lng != null) {
          _points[v.id] = LatLng(v.lat!, v.lng!);
        }
      }
      setState(() => _venues = list);
      _fitAll();
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException
          ? e.message
          : 'Không tải được danh sách sân.';
      if (_venues == null) {
        setState(() => _error = msg);
      } else {
        showAppToast(context, msg);
      }
    }
  }

  String get _q => _ctrl.text;

  /// Sân sau khi lọc môn.
  List<Venue> get _all => (_venues ?? const <Venue>[])
      .where((v) => !_off.contains(v.uiSport))
      .toList();

  /// Sân khớp từ khóa (tìm không dấu), có vị trí của tôi thì xếp gần trước.
  List<Venue> get _matches {
    const stop = {'tp', 'hcm', 'tphcm', 'ho', 'chi', 'minh'};
    final split = RegExp(r'[\s,./\-]+');
    // Gõ theo quận thì khớp nguyên từ: "Quận 1" không ra sân "Quận 10".
    final exact = isDistrictQuery(_q);
    final tokens = normalizeVi(_q)
        .split(split)
        .where((t) => t.isNotEmpty && !stop.contains(t))
        .toList();
    // Tìm trên TẤT CẢ môn (chip môn chỉ ẩn/hiện ghim trên bản đồ).
    final out = (_venues ?? const <Venue>[]).where((v) {
      if (tokens.isEmpty) return true;
      final words = normalizeVi(
        '${v.name} ${v.street} ${v.ward} ${v.uiSport.label}',
      ).split(split);
      return tokens.every(
        (t) => words.any((w) => exact ? w == t : w.startsWith(t)),
      );
    }).toList();
    if (_me != null) out.sort((a, b) => _dist(a).compareTo(_dist(b)));
    return out;
  }

  /// Chỉ báo "không còn cấp quận" khi không có sân nào khớp (tên sân có thể chứa "Quận 10").
  bool get _showDistrictNote => isDistrictQuery(_q) && _matches.isEmpty;

  Venue? _selectedVenue() {
    for (final v in _venues ?? const <Venue>[]) {
      if (v.id == _selectedId) return v;
    }
    return null;
  }

  double _dist(Venue v) {
    final p = _points[v.id];
    if (p == null || _me == null) return double.infinity;
    return Geolocator.distanceBetween(
      _me!.latitude,
      _me!.longitude,
      p.latitude,
      p.longitude,
    );
  }

  String? _distText(Venue v) {
    final d = _dist(v);
    if (d.isInfinite) return null;
    return d < 1000 ? '${d.round()} m' : '${(d / 1000).toStringAsFixed(1)} km';
  }

  // ================= HÀNH ĐỘNG =================

  /// Thu phóng để thấy hết các sân đang hiện (và vị trí của tôi nếu có).
  void _fitAll() {
    if (!_mapReady) return;
    final list = _q.trim().isNotEmpty ? _matches : _all;
    final pts = <LatLng>[
      for (final v in list)
        if (_points[v.id] != null) _points[v.id]!,
      ?_me,
    ];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _map.move(pts.first, 15);
      return;
    }
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: pts,
        padding: const EdgeInsets.fromLTRB(40, 150, 40, 60),
        maxZoom: 16,
      ),
    );
  }

  void _submit() {
    if (_q.trim().isEmpty) return;
    RecentSearches.add(_q.trim());
    _focus.unfocus();
    setState(() {
      _showResults = true;
      _selectedId = null;
    });
    // Đợi khung bản đồ co lại (nhường chỗ danh sách kết quả) rồi mới thu phóng.
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _fitAll();
    });
  }

  void _pick(Venue v) {
    _focus.unfocus();
    setState(() {
      _selectedId = v.id;
      _showResults = false;
    });
    final p = _points[v.id];
    if (p != null && _mapReady) {
      _map.move(p, _map.camera.zoom < 15 ? 15 : _map.camera.zoom);
    }
  }

  void _cancel() {
    _focus.unfocus();
    _ctrl.clear();
    setState(() {
      _showResults = false;
      _selectedId = null;
    });
  }

  void _openVenue(Venue v) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => VenueDetailScreen(venue: v)),
  );

  Future<void> _directions(Venue v) async {
    final p = _points[v.id];
    final dest = p != null
        ? '${p.latitude},${p.longitude}'
        : Uri.encodeComponent('${v.name}, ${v.address}');
    try {
      final ok = await launchUrl(
        Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$dest'),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) showAppToast(context, 'Không mở được Google Maps.');
    } catch (_) {
      if (mounted) showAppToast(context, 'Không mở được Google Maps.');
    }
  }

  /// [silent]: tự chạy khi mở tab, lỗi thì không báo và không mở Cài đặt.
  Future<void> _myLocation({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted && !silent) {
          showAppToast(context, 'Hãy bật định vị (GPS) trên máy rồi thử lại.');
        }
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        if (mounted && !silent) {
          showAppToast(context, 'Bạn chưa cho phép app dùng vị trí.');
        }
        return;
      }
      if (perm == LocationPermission.deniedForever) {
        if (silent) return;
        if (mounted) {
          showAppToast(
            context,
            'Quyền vị trí đã bị tắt. Hãy bật lại trong Cài đặt của máy.',
          );
        }
        await Geolocator.openAppSettings();
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;
      setState(() => _me = LatLng(pos.latitude, pos.longitude));
      if (!silent) {
        if (_mapReady) _map.move(_me!, 15);
      } else if (_selectedId == null && !_showResults) {
        _fitAll(); // thấy cả vị trí của tôi lẫn các sân
      }
    } catch (_) {
      if (mounted && !silent) {
        showAppToast(context, 'Không lấy được vị trí. Thử lại sau.');
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  // ================= GIAO DIỆN =================

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final h = MediaQuery.of(context).size.height;
    final focused = _focus.hasFocus;
    final selected = _selectedVenue();
    // Có từ khóa: hiện ghim mọi sân khớp (kể cả môn đang tắt). Không thì theo chip môn.
    final shown = _q.trim().isNotEmpty ? _matches : _all;
    if (selected != null && !shown.contains(selected)) shown.add(selected);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            bottom: _showResults ? h * 0.42 : 0,
            child: _mapView(shown),
          ),
          if (_venues == null && _error == null)
            const Center(
              child: CircularProgressIndicator(color: AppColors.darkGreen),
            ),
          if (_error != null)
            Positioned(left: 16, right: 16, bottom: 24, child: _errorBanner()),
          if (_noPinsNote() case final note?)
            Positioned(
              left: 16,
              right: 80,
              bottom: 24,
              child: _infoBanner(note),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'map_fit',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.darkGreen,
                    tooltip: 'Xem tất cả sân',
                    onPressed: _fitAll,
                    child: const Icon(Icons.zoom_out_map),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: 'map_me',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.darkGreen,
                    tooltip: 'Vị trí của tôi',
                    onPressed: _locating ? null : _myLocation,
                    child: _locating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.darkGreen,
                            ),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ],
              ),
            ),
          if (_showResults)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: h * 0.42,
              child: _results(),
            ),
          if (selected != null && !focused)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: VenuePhotoCard(
                venue: toMockVenue(selected),
                imageHeight: 100,
                onTap: () => _openVenue(selected),
                onClose: () => setState(() => _selectedId = null),
                footer: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _directions(selected),
                        icon: const Icon(Icons.directions, size: 18),
                        label: const Text('Chỉ đường'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _openVenue(selected),
                        child: const Text('Xem chi tiết'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mapView(List<Venue> shown) {
    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: _hcm,
        initialZoom: 12,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapReady: () {
          _mapReady = true;
          _fitAll();
        },
        onTap: (_, _) {
          _focus.unfocus();
          if (_selectedId != null) setState(() => _selectedId = null);
        },
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://api.maptiler.com/maps/streets-v2/256/{z}/{x}/{y}@2x.png?key=$mapTilerKey',
          userAgentPackageName: 'com.example.san_nha',
        ),
        MarkerLayer(
          markers: [
            for (final v in shown)
              if (_points[v.id] != null)
                Marker(
                  point: _points[v.id]!,
                  width: 46,
                  height: 46,
                  alignment: Alignment.topCenter,
                  child: _pin(v),
                ),
            if (_me != null)
              Marker(point: _me!, width: 22, height: 22, child: _meDot()),
          ],
        ),
        const SimpleAttributionWidget(
          source: Text('© MapTiler © OpenStreetMap'),
        ),
      ],
    );
  }

  Widget _pin(Venue v) {
    final size = v.id == _selectedId ? 46.0 : 38.0;
    return GestureDetector(
      onTap: () => _pick(v),
      child: Align(
        alignment: Alignment.bottomCenter,
        // Chóp icon location_on cách đáy 2/24 cỡ icon: dịch xuống để chóp chỉ đúng tọa độ.
        child: Transform.translate(
          offset: Offset(0, size / 12),
          child: Icon(
            Icons.location_on,
            size: size,
            color: v.accepting ? v.uiSport.color : AppColors.muted,
            shadows: const [Shadow(color: Colors.black45, blurRadius: 5)],
          ),
        ),
      ),
    );
  }

  Widget _meDot() => Container(
    decoration: BoxDecoration(
      color: Colors.blue,
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
    ),
  );

  /// Ghi chú khi tải xong mà bản đồ không có ghim nào (null = không cần ghi chú).
  String? _noPinsNote() {
    final venues = _venues;
    if (venues == null || _error != null) return null;
    if (_focus.hasFocus || _showResults || _selectedId != null) return null;
    if (venues.isEmpty) return 'Chưa có sân nào trên hệ thống.';
    if (_points.isEmpty) return 'Các sân chưa có vị trí trên bản đồ.';
    return null;
  }

  Widget _infoBanner(String text) => Material(
    elevation: 3,
    borderRadius: BorderRadius.circular(12),
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 20, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5))),
        ],
      ),
    ),
  );

  Widget _errorBanner() => Material(
    elevation: 3,
    borderRadius: BorderRadius.circular(12),
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 20, color: AppColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_error!, style: const TextStyle(fontSize: 12.5)),
          ),
          TextButton(onPressed: _load, child: const Text('Thử lại')),
        ],
      ),
    ),
  );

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
                ? IconButton(
                    onPressed: _cancel,
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  )
                : const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.darkGreen,
                    ),
                  ),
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
                ? IconButton(
                    onPressed: () => setState(_ctrl.clear),
                    icon: const Icon(Icons.close, size: 18),
                  )
                : IconButton(
                    onPressed: _submit,
                    icon: const Icon(Icons.search, size: 18),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown() {
    final children = <Widget>[];
    if (_q.trim().isEmpty) {
      if (RecentSearches.items.isEmpty) {
        children.add(const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Text(
            'Chưa có tìm kiếm gần đây. Gõ tên sân, tên đường hoặc phường mới.',
            style: TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ));
      } else {
        children.add(Row(
          children: [
            Expanded(child: _dh('Tìm kiếm gần đây')),
            TextButton(onPressed: () => setState(RecentSearches.clear), child: const Text('Xóa')),
          ],
        ));
      }
      for (final r in RecentSearches.items) {
        children.add(
          _ditem(Icons.history, r, null, () {
            _ctrl.text = r;
            _submit();
          }),
        );
      }
    } else if (_showDistrictNote) {
      children.add(
        const Padding(
          padding: EdgeInsets.all(12),
          child: NoteBox(
            kind: NoteKind.warn,
            text: 'TP.HCM không còn cấp quận, huyện từ 01/07/2025. Hãy tìm theo tên sân hoặc tên phường mới, ví dụ “Phường Tây Thạnh”.',
          ),
        ),
      );
    } else {
      final m = _matches;
      if (m.isEmpty) {
        children.add(
          EmptyView(
            message:
                'Không tìm thấy sân nào khớp “$_q”. Thử tên sân, tên đường hoặc tên phường mới.',
          ),
        );
      } else {
        children.add(_dh('Sân'));
        for (final v in m.take(5)) {
          children.add(
            _ditem(null, v.name, v.address, () {
              RecentSearches.add(v.name);
              _pick(v);
            }, dot: v.uiSport.color),
          );
        }
        children.add(
          _ditem(
            Icons.search,
            'Xem tất cả ${m.length} kết quả',
            'Hoặc nhấn Enter',
            _submit,
            highlight: true,
          ),
        );
      }
    }
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 380),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 6),
        children: children,
      ),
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
      child: _showDistrictNote
          ? const Padding(
              padding: EdgeInsets.all(16),
              child: NoteBox(
                kind: NoteKind.warn,
                text: 'TP.HCM không còn cấp quận, huyện từ 01/07/2025. Hãy tìm theo tên sân hoặc tên phường mới.',
              ),
            )
          : m.isEmpty
          ? EmptyView(
              message:
                  'Không tìm thấy sân nào khớp “$_q”. Thử tên sân, tên đường hoặc tên phường mới.',
            )
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              children: [
                _dh('${m.length} kết quả cho “$_q”'),
                for (final v in m)
                  _ditem(
                    null,
                    v.name,
                    '${v.address}\n'
                    '${_distText(v) == null ? '' : '${_distText(v)} · '}'
                    'Từ ${formatMoney(v.prices.weekday)}/giờ · $venueHoursText'
                    '${_points[v.id] == null ? ' · chưa có vị trí trên bản đồ' : ''}',
                    () => _pick(v),
                    dot: v.uiSport.color,
                    chevron: true,
                  ),
              ],
            ),
    );
  }

  Widget _dh(String t) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: AppColors.muted,
      ),
    ),
  );

  Widget _ditem(
    IconData? icon,
    String title,
    String? sub,
    VoidCallback onTap, {
    Color? dot,
    bool highlight = false,
    bool chevron = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (dot != null)
              SportDot(color: dot, size: 12)
            else
              Icon(icon, size: 18, color: AppColors.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: highlight ? AppColors.darkGreen : AppColors.text,
                    ),
                  ),
                  if (sub != null)
                    Text(
                      sub,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
            ),
            if (chevron)
              const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
