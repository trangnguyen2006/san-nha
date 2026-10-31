import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../core/api_config.dart';

/// Lỗi từ API. message là câu tiếng Việt, hiện thẳng cho người dùng được.
class ApiException implements Exception {
  final int status; // 0 = không kết nối được server
  final String message;
  ApiException(this.status, this.message);

  @override
  String toString() => message;
}

Map<String, dynamic> asMap(dynamic v) => Map<String, dynamic>.from(v as Map);
List<Map<String, dynamic>> asList(dynamic v) =>
    (v as List).map((e) => asMap(e)).toList();

/// Mọi request tới backend đi qua đây: gắn token, đọc lỗi tiếng Việt.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _http = http.Client();

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$apiBaseUrl$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<Map<String, String>> _headers(bool auth) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw ApiException(401, 'Vui lòng đăng nhập.');
      final String? token;
      try {
        token = await user.getIdToken();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'network-request-failed') {
          throw ApiException(0, 'Không có kết nối mạng.');
        }
        throw ApiException(
          401,
          'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.',
        );
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String path,
          {Map<String, String>? query, bool auth = false}) =>
      _send(() async =>
          _http.get(_uri(path, query), headers: await _headers(auth)));

  Future<dynamic> post(String path, {Object? body, bool auth = false}) =>
      _send(() async => _http.post(_uri(path),
          headers: await _headers(auth), body: jsonEncode(body ?? {})));

  Future<dynamic> put(String path, {Object? body, bool auth = false}) =>
      _send(() async => _http.put(_uri(path),
          headers: await _headers(auth), body: jsonEncode(body ?? {})));

  Future<dynamic> patch(String path, {Object? body, bool auth = false}) =>
      _send(() async => _http.patch(_uri(path),
          headers: await _headers(auth), body: jsonEncode(body ?? {})));

  /// Tải file lên (multipart/form-data). Luôn cần đăng nhập.
  Future<dynamic> upload(
    String path, {
    required List<int> bytes,
    required String filename,
    String field = 'file',
  }) =>
      _send(() async {
        final req = http.MultipartRequest('POST', _uri(path));
        final headers = await _headers(true);
        headers.remove('Content-Type'); // để http tự đặt kiểu multipart
        req.headers.addAll(headers);
        req.files.add(
            http.MultipartFile.fromBytes(field, bytes, filename: filename));
        return http.Response.fromStream(await _http.send(req));
      });

  Future<dynamic> _send(Future<http.Response> Function() call) async {
    http.Response res;
    try {
      res = await call().timeout(const Duration(seconds: 15));
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
          0, 'Không kết nối được máy chủ. Kiểm tra mạng hoặc server.');
    }

    dynamic data;
    final text = utf8.decode(res.bodyBytes);
    if (text.isNotEmpty) {
      try {
        data = jsonDecode(text);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final message = (data is Map && data['error'] is String)
        ? data['error'] as String
        : 'Lỗi máy chủ (${res.statusCode}).';
    throw ApiException(res.statusCode, message);
  }
}
