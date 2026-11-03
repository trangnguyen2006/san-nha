import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/app_routes.dart';
import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../mock/mock_data.dart' show Sport, SportInfo;
import '../../../models/venue.dart';
import '../../../services/api_client.dart';
import '../../../services/push_service.dart';
import '../../../services/venue_service.dart';
import '../../../widgets/app_dialogs.dart';
import '../../../widgets/filter_chips.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../../auth/session.dart';
import '../venue/venue_adapter.dart';
import '../venue/venue_photo_card.dart';
import '../venue/venue_detail_screen.dart';
import 'notification_feed.dart';
import 'notifications_screen.dart';

/// Module B (Trang) – Trang chủ: danh sách sân từ API, tìm kiếm, lọc theo môn.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = VenueService();

  String _query = '';
  Sport? _sport;

  /// null = chưa tải xong lần đầu
  List<Venue>? _venues;

  /// Lỗi khi tải lần đầu (chưa có dữ liệu để hiện)
  String? _error;

  // Có push đến hoặc quay lại app -> tải lại số trên chuông
  late final StreamSubscription<Object?> _pushSub;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _pushSub = PushService.instance.onMessage.listen((_) => _reloadBell());
    _lifecycle = AppLifecycleListener(onResume: _reloadBell);
  }

  @override
  void dispose() {
    _pushSub.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _reloadBell() async {
    try {
      await NotificationFeed.load();
    } catch (_) {
      // im lặng: chuông chỉ là phụ, giữ số cũ
    }
    if (mounted) setState(() {});
  }

  /// Tải danh sách sân. Dùng cho lần đầu, kéo xuống tải lại và nút Thử lại.
  Future<void> _load() async {
    try {
      final list = await _service.getAll();
      if (!mounted) return;
      setState(() {
        _venues = list;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException
          ? e.message
          : 'Không tải được danh sách sân.';
      if (_venues == null) {
        setState(() => _error = msg); // chưa có dữ liệu -> hiện màn lỗi
      } else {
        showAppToast(
          context,
          msg,
        ); // đã có dữ liệu -> giữ danh sách cũ, chỉ báo lỗi
      }
    }
  }

  bool _notifLoading = false;

  /// Đã tự tải thông báo cho tài khoản nào. Tải lỗi thì không tự tải lại mỗi lần
  /// vẽ màn (gõ tìm kiếm...), chỉ tải lại khi đổi tài khoản hoặc kéo xuống.
  bool _notifTried = false;
  String? _notifTriedUid;

  /// Tải thông báo cho chuông. Lỗi thì bỏ qua (không ảnh hưởng danh sách sân).
  Future<void> _loadNotifications() async {
    if (_notifLoading) return;
    _notifLoading = true;
    _notifTried = true;
    _notifTriedUid = FirebaseAuth.instance.currentUser?.uid;
    try {
      await NotificationFeed.load();
    } catch (_) {
      // im lặng: chuông chỉ là phụ
    }
    _notifLoading = false;
    if (mounted) setState(() {});
  }

  void _retry() {
    setState(() => _error = null); // quay lại vòng xoay đang tải
    _load();
  }

  /// Lọc theo môn + tìm không dấu theo tên / đường / phường.
  List<Venue> _filtered() {
    const stop = {'tp', 'hcm', 'tphcm', 'ho', 'chi', 'minh'};
    final split = RegExp(r'[\s,./\-]+');
    final tokens = normalizeVi(_query)
        .split(split)
        .where((t) => t.isNotEmpty && !stop.contains(t))
        .toList();

    final out = _venues!.where((v) {
      final sport = sportFromCode(v.sport);
      if (_sport != null && sport != _sport) return false;
      if (tokens.isEmpty) return true;
      final words = normalizeVi(
        '${v.name} ${v.street} ${v.ward} ${sport.label}',
      ).split(split);
      return tokens.every((t) => words.any((w) => w.startsWith(t)));
    }).toList();

    // Sân đang nhận khách lên trước, cùng nhóm thì xếp theo tên
    out.sort((a, b) {
      if (a.accepting != b.accepting) return a.accepting ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _header(context),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: AppSearchField(
              hint: 'Tìm tên sân, đường, phường',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SportFilterChips(
            selected: _sport,
            onChanged: (s) => setState(() => _sport = s),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    // Đang tải lần đầu
    if (_venues == null && _error == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkGreen),
      );
    }
    // Lỗi lần đầu
    if (_venues == null) {
      return _ErrorBox(message: _error!, onRetry: _retry);
    }

    final list = _filtered();
    return RefreshIndicator(
      color: AppColors.darkGreen,
      onRefresh: () async {
        await Future.wait([_load(), _loadNotifications()]);
      },
      child: list.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                EmptyView(
                  message: _venues!.isEmpty
                      ? 'Chưa có sân nào. Kéo xuống để tải lại.'
                      : 'Chưa có sân ${_sport == null ? '' : '${_sport!.label.toLowerCase()} '}phù hợp. Thử bỏ bớt từ khoá hoặc chọn môn khác.',
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) => VenuePhotoCard(
                venue: toMockVenue(list[i]),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => VenueDetailScreen(venue: list[i]),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _header(BuildContext context) {
    // Mở app / đăng nhập / đăng xuất / đổi tài khoản -> tải lại thông báo sau khi vẽ xong.
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final triedThisUser = _notifTried && _notifTriedUid == uid;
    if (NotificationFeed.stale && !_notifLoading && !triedThisUser) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadNotifications());
    }
    final unread = NotificationFeed.loggedIn ? NotificationFeed.unread : 0;
    final me = Session.me;
    final customer = (me != null && !me.isAdmin) ? me : null;
    final d = DateTime.now();
    return GreenHeader(
      // Logo cao đúng bằng khối chữ bên cạnh: từ dòng ngày đến hàng nút Đăng nhập / lời chào
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AspectRatio(aspectRatio: 1, child: LogoBox()),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${weekdayLong(d)}, ${formatDate(d)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (customer != null)
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        children: [
                          const TextSpan(text: 'Xin chào, '),
                          TextSpan(
                            text: customer.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    )
                  else
                    Row(
                      children: [
                        _headerButton(
                          'Đăng nhập',
                          true,
                          () => Navigator.pushNamed(context, AppRoutes.login),
                        ),
                        const SizedBox(width: 8),
                        _headerButton(
                          'Đăng ký',
                          false,
                          () =>
                              Navigator.pushNamed(context, AppRoutes.register),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Center(
              child: _circleButton(
                icon: Icons.notifications_none,
                badge: unread,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ).then((_) => setState(() {})),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerButton(String text, bool filled, VoidCallback onTap) {
    return SizedBox(
      height: 34,
      child: filled
          ? ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.darkGreen,
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: AppText.button(size: 12),
              ),
              child: Text(text),
            )
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: AppText.button(size: 12),
              ),
              child: Text(text),
            ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
    int badge = 0,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white.withAlpha(36),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: Colors.white, size: 20),
            ),
          ),
        ),
        if (badge > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.darkGreen, width: 1.5),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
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
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}
