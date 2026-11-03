import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/push_service.dart';
import '../../../widgets/form_widgets.dart';
import '../../../widgets/headers.dart';
import '../../../widgets/state_views.dart';
import '../../auth/auth_guard.dart';
import '../activity/receipt_screen.dart';
import 'notification_feed.dart';

/// Module B (Trang) – Thông báo, dựng từ đơn của tôi (duyệt / từ chối / hủy).
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // stale: chưa tải lần nào hoặc vừa đổi tài khoản -> chưa được hiện danh sách cũ
  bool _loading = NotificationFeed.stale;
  String? _error;

  // Đang mở màn này mà có push đến hoặc quay lại app -> cập nhật danh sách
  late final StreamSubscription<Object?> _pushSub;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _pushSub = PushService.instance.onMessage.listen((_) => _refresh());
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _pushSub.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Tải ngầm: lỗi thì giữ danh sách đang hiện, không đổi sang màn lỗi.
  Future<void> _refresh() async {
    try {
      await NotificationFeed.load();
    } catch (_) {
      return;
    }
    if (mounted) setState(() => _error = null);
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = NotificationFeed.stale;
      _error = null;
    });
    try {
      await NotificationFeed.load();
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Không tải được thông báo.';
        _loading = false;
      });
    }
  }

  Future<void> _login() async {
    if (await requireLogin(context) && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final showReadAll =
        !_loading && NotificationFeed.loggedIn && NotificationFeed.unread > 0;
    return Scaffold(
      appBar: SubPageAppBar(
        title: 'Thông báo',
        actions: [
          if (showReadAll)
            TextButton(
              onPressed: () => setState(NotificationFeed.markAllRead),
              child: const Text('Đọc tất cả'),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.darkGreen),
            )
          : RefreshIndicator(
              color: AppColors.darkGreen,
              onRefresh: _load,
              child: _body(),
            ),
    );
  }

  Widget _message(String text, {String? button, VoidCallback? onPressed}) =>
      ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          EmptyView(message: text),
          if (button != null)
            Center(
              child: SmallButton(label: button, onPressed: onPressed),
            ),
        ],
      );

  Widget _body() {
    if (!NotificationFeed.loggedIn) {
      return _message(
        'Đăng nhập để xem thông báo',
        button: 'Đăng nhập',
        onPressed: _login,
      );
    }
    if (_error != null) {
      return _message(_error!, button: 'Thử lại', onPressed: _load);
    }
    final list = NotificationFeed.items;
    if (list.isEmpty) {
      return _message(
        'Chưa có thông báo nào. Khi đơn được duyệt, bị từ chối hoặc bị hủy, thông báo sẽ hiện ở đây.',
      );
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final n = list[i];
        final good = NotificationFeed.isGood(n);
        return InkWell(
          onTap: () {
            setState(() => NotificationFeed.markRead(n));
            final code = n.orderCode;
            if (code != null) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ReceiptScreen.byCode(code: code)),
              );
            }
          },
          child: Container(
            color: n.read ? Colors.white : AppColors.lightGreen,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: good ? AppColors.okBg : AppColors.redBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    good ? Icons.check_circle_outline : Icons.block,
                    size: 20,
                    color: good ? AppColors.darkGreen : AppColors.red,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatHourMinute(n.time)} · ${formatDayMonth(n.time)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.disabledText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!n.read)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6, left: 8),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
