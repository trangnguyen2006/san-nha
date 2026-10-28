import '../models/app_user.dart';
import 'api_client.dart';

/// API hồ sơ người dùng.
class UserService {
  final _api = ApiClient.instance;

  /// POST /users/lookup: tra số điện thoại ra email (không cần đăng nhập).
  Future<String> emailByPhone(String phone) async {
    final res = asMap(
      await _api.post('/users/lookup', body: {'phone': phone}, auth: false),
    );
    return res['email'] as String;
  }

  /// GET /users/me. Trả về null nếu tài khoản chưa có hồ sơ.
  Future<AppUser?> getMe() async {
    try {
      return AppUser.fromJson(asMap(await _api.get('/users/me', auth: true)));
    } on ApiException catch (e) {
      if (e.status == 404) return null;
      rethrow;
    }
  }

  /// POST /users/me: tạo hồ sơ sau khi đăng ký (luôn là khách).
  Future<AppUser> createMe({
    required String name,
    required String phone,
  }) async => AppUser.fromJson(
    asMap(
      await _api.post(
        '/users/me',
        body: {'name': name, 'phone': phone},
        auth: true,
      ),
    ),
  );

  /// PATCH /users/me: màn Thông tin cơ bản.
  Future<void> updateMe({String? name, String? phone}) => _api.patch(
    '/users/me',
    body: {'name': ?name, 'phone': ?phone},
    auth: true,
  );
}
