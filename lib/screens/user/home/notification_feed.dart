import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/dates.dart';
import '../../../models/booking.dart';
import '../../../services/booking_service.dart';

/// Một thông báo về đơn (được duyệt / bị từ chối / bị hủy).
class AppNotification {
  AppNotification({
    required this.title,
    required this.body,
    required this.time,
    this.orderCode,
    this.read = false,
  });
  final String title;
  final String body;
  final DateTime time;
  final String? orderCode;
  bool read;
}

/// Thông báo dựng từ đơn của tôi (GET /bookings/mine) vì backend chưa có API thông báo.
/// Trạng thái "đã đọc" lưu trên máy (shared_preferences), tắt app mở lại vẫn nhớ.
class NotificationFeed {
  NotificationFeed._();

  /// Danh sách thông báo hiện tại (mới nhất ở đầu).
  static final List<AppNotification> items = [];

  /// Đã tải từ API ít nhất một lần chưa.
  static bool loaded = false;

  /// Tài khoản của lần tải gần nhất (để biết đã đổi tài khoản chưa).
  static String? _uid;

  /// Đã đăng nhập / đăng xuất / đổi tài khoản kể từ lần tải trước.
  static bool get stale =>
      FirebaseAuth.instance.currentUser?.uid != _uid || !loaded;

  /// Thông báo đã đọc (mã đơn + tiêu đề), lưu trên máy.
  static final Set<String> _readKeys = {};
  static const _prefsKey = 'notif_read_keys';
  static bool _readLoaded = false;

  static bool get loggedIn => FirebaseAuth.instance.currentUser != null;

  static String _key(AppNotification n) => '${n.orderCode}|${n.title}';

  static Future<void> _loadRead() async {
    if (_readLoaded) return;
    try {
      final p = await SharedPreferences.getInstance();
      _readKeys.addAll(p.getStringList(_prefsKey) ?? const []);
    } catch (_) {
      // không đọc được thì coi như chưa đọc gì
    }
    _readLoaded = true;
  }

  static Future<void> _saveRead() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_prefsKey, _readKeys.toList());
    } catch (_) {
      // lưu lỗi thì bỏ qua, lần sau lưu lại
    }
  }

  static Future<void>? _running;
  static bool _again = false;

  /// Tải đơn của tôi rồi dựng lại danh sách thông báo.
  /// Trang chủ và màn Thông báo có thể gọi cùng lúc: chỉ chạy một lần tải.
  /// Gọi trong lúc đang tải (vd. push vừa đến) thì tải thêm một lần nữa,
  /// vì lần đang chạy có thể đã đọc dữ liệu cũ.
  static Future<void> load() {
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loadLoop().whenComplete(() => _running = null);
  }

  static Future<void> _loadLoop() async {
    do {
      _again = false;
      await _fetch();
    } while (_again);
  }

  static Future<void> _fetch() async {
    await _loadRead();
    if (!loggedIn) {
      items.clear();
      _uid = null;
      loaded = true;
      return;
    }
    final bookings = await BookingService().getMine();
    final list =
        bookings.map(_toNotification).whereType<AppNotification>().toList()
          ..sort((a, b) => b.time.compareTo(a.time));
    items
      ..clear()
      ..addAll(list);
    _uid = FirebaseAuth.instance.currentUser?.uid;
    loaded = true;
  }

  static void markRead(AppNotification n) {
    n.read = true;
    if (_readKeys.add(_key(n))) _saveRead();
  }

  static void markAllRead() {
    for (final n in items) {
      n.read = true;
      _readKeys.add(_key(n));
    }
    _saveRead();
  }

  static int get unread => items.where((n) => !n.read).length;

  /// Thông báo này là tin tốt (được duyệt) hay xấu (từ chối / hủy).
  static bool isGood(AppNotification n) => n.title.endsWith('được duyệt');

  static AppNotification? _toNotification(Booking b) {
    if (b.isPending) return null; // đơn đang chờ: chưa có gì để báo
    final what = b.isCourt ? 'Đơn đặt sân' : 'Đăng ký giải';
    final String title;
    if (b.isApproved) {
      title = '$what đã được duyệt';
    } else if (b.cancelType == 'rejected') {
      title = '$what bị từ chối';
    } else if (b.isExpired) {
      title = '$what đã hết hạn giữ chỗ';
    } else {
      title = '$what đã bị hủy';
    }
    final detail = b.isCourt ? _courtText(b) : (b.tournamentName ?? 'Giải đấu');
    final n = AppNotification(
      title: title,
      body: '$detail · Mã ${b.code}',
      time: b.decidedAt ?? b.paidAt ?? b.createdAt ?? DateTime.now(),
      orderCode: b.code,
    );
    n.read = _readKeys.contains(_key(n));
    return n;
  }

  static String _courtText(Booking b) {
    final parts = <String>[
      b.venueName ?? 'Sân',
      if (b.court != null) 'Sân ${b.court}',
    ];
    if (b.start != null) {
      parts.add(
        b.mode == 'cd' ? 'cố định từ ${showDay(b.start!)}' : showDay(b.start!),
      );
    }
    if (b.hours.isNotEmpty) {
      final h = [...b.hours]..sort();
      parts.add('${h.first}:00–${h.last + 1}:00');
    }
    return parts.join(', ');
  }
}
