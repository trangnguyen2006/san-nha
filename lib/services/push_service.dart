import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_client.dart';

/// Thông báo đẩy (Firebase Cloud Messaging).
///
/// - Tự gửi FCM token lên server mỗi khi có người đăng nhập (nghe authStateChanges),
///   nên KHÔNG cần sửa màn Đăng nhập / Đăng ký.
/// - Gọi [unregister] TRƯỚC khi đăng xuất (đã gắn sẵn trong AuthService.signOut).
/// - App đang mở: tự hiện thông báo hệ thống (bật lên đầu màn hình, có âm thanh)
///   bằng flutter_local_notifications. App ở ngoài: Android tự hiện.
/// - Trang chủ (chuông) và màn Thông báo nghe [onMessage] để tải lại danh sách.
/// - Mọi lỗi chỉ ghi log, không bao giờ làm hỏng việc chính của app.
class PushService {
  PushService._();
  static final instance = PushService._();

  /// Gắn vào MaterialApp (main.dart). Dùng dự phòng khi không hiện được thông báo hệ thống.
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  /// Kênh thông báo "quan trọng": bật lên đầu màn hình và có âm thanh.
  /// Backend gửi kèm cùng id này (services/push.js) để lúc app ở ngoài cũng dùng kênh này.
  static const _channel = AndroidNotificationChannel(
    'san_nha_alerts',
    'Thông báo đơn đặt',
    description: 'Duyệt, hủy, nhận tiền cho đơn đặt sân và đăng ký giải',
    importance: Importance.high,
  );

  final _messaging = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();
  final _api = ApiClient.instance;
  final _incoming = StreamController<RemoteMessage>.broadcast();

  bool _started = false;
  bool _localReady = false;
  String? _sentForUid; // tài khoản đã gửi token, tránh gửi lặp
  int _nextId = 0;

  /// Báo mỗi khi có thông báo đến lúc app đang mở.
  Stream<RemoteMessage> get onMessage => _incoming.stream;

  /// Gọi 1 lần sau Firebase.initializeApp (trong main.dart).
  Future<void> start() async {
    if (_started) return;
    _started = true;

    // Chuẩn bị thông báo hệ thống + tạo kênh "quan trọng"
    try {
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);
      _localReady = true;
    } catch (e) {
      debugPrint('[push] Không khởi tạo được thông báo hệ thống: $e');
    }

    // Android 13+ hiện hộp thoại xin quyền thông báo
    try {
      await _messaging.requestPermission();
    } catch (e) {
      debugPrint('[push] Không xin được quyền thông báo: $e');
    }

    // Có người đăng nhập -> gửi token; đăng xuất -> quên tài khoản cũ
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _sentForUid = null;
      } else {
        _register(user.uid);
      }
    });

    // Firebase đôi khi đổi token -> gửi lại token mới
    _messaging.onTokenRefresh.listen((_) {
      _sentForUid = null;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) _register(user.uid);
    });

    // App đang mở trên màn hình: Android không tự hiện -> mình tự hiện
    FirebaseMessaging.onMessage.listen((message) {
      _incoming.add(message);
      _showForeground(message);
    });
  }

  Future<void> _register(String uid) async {
    if (_sentForUid == uid) return;
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      debugPrint('[push] FCM token: $token'); // dùng để gửi thử từ Firebase Console
      await _api.post('/push/token', auth: true, body: {'token': token});
      _sentForUid = uid;
    } catch (e) {
      debugPrint('[push] Không gửi được token lên server: $e');
    }
  }

  /// Gọi khi còn đăng nhập, ngay TRƯỚC khi đăng xuất:
  /// máy này thôi nhận thông báo của tài khoản cũ. Tối đa 5 giây, lỗi thì bỏ qua.
  /// Gọi cả lúc mở app (Session.startup), nên không được làm app chờ lâu hơn thế.
  Future<void> unregister() async {
    try {
      await _removeToken().timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('[push] Không xóa được token: $e');
    }
    _sentForUid = null;
  }

  Future<void> _removeToken() async {
    final token = await _messaging.getToken();
    if (token != null && FirebaseAuth.instance.currentUser != null) {
      await _api.post('/push/token/remove', auth: true, body: {'token': token});
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    if (_localReady) {
      try {
        await _local.show(
          id: _nextId++,
          title: n.title,
          body: n.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _channel.id,
              _channel.name,
              channelDescription: _channel.description,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
        return;
      } catch (e) {
        debugPrint('[push] Không hiện được thông báo hệ thống: $e');
      }
    }
    // Dự phòng: hiện thanh báo trong app
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (n.title != null)
              Text(n.title!, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (n.body != null) Text(n.body!),
          ],
        ),
      ),
    );
  }
}