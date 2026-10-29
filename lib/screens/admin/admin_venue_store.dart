import 'package:flutter/foundation.dart';

import '../../mock/mock_data.dart';
import '../../models/venue.dart';
import '../../services/api_client.dart';
import '../../services/venue_service.dart';
import '../user/venue/venue_adapter.dart';

/// Module A (Trinh) – Kho sân của admin: tải, thêm, sửa, tạm ngưng qua API.
/// Dùng chung cho Quản lý sân, Chi tiết sân, Thêm/sửa sân.
/// Chép danh sách sang MockData.venues để các màn chưa nối API (giải đấu...) vẫn tra được sân.
class AdminVenueStore extends ChangeNotifier {
  AdminVenueStore._();
  static final AdminVenueStore instance = AdminVenueStore._();

  final _service = VenueService();

  /// null = chưa tải xong lần đầu
  List<MockVenue>? venues;

  /// Lỗi của lần tải gần nhất
  String? error;

  static String messageOf(Object e) => e is ApiException ? e.message : 'Đã có lỗi xảy ra, vui lòng thử lại.';

  /// Tải lại toàn bộ danh sách sân từ server.
  Future<void> load() async {
    // Chỉ báo cập nhật khi đang có lỗi (để màn lỗi đổi sang vòng xoay "đang tải")
    if (error != null) {
      error = null;
      notifyListeners();
    }
    try {
      final list = await _service.getAll();
      _set(list.map(toMockVenue).toList());
    } catch (e) {
      error = messageOf(e);
    }
    notifyListeners();
  }

  MockVenue? byId(String id) {
    for (final v in venues ?? const <MockVenue>[]) {
      if (v.id == id) return v;
    }
    return null;
  }

  /// Thêm sân (isNew = true) hoặc sửa sân. Lỗi thì ném ra để form hiện thông báo.
  Future<void> save(Venue venue, {required bool isNew}) async {
    final saved = isNew ? await _service.create(venue) : await _service.update(venue);
    final m = toMockVenue(saved);
    final list = [...?venues];
    final i = list.indexWhere((x) => x.id == m.id);
    if (i >= 0) {
      list[i] = m;
    } else {
      list.add(m);
    }
    _set(list);
    notifyListeners();
  }

  /// Bật / tắt nhận khách. Đổi trên màn hình ngay, lỗi thì trả lại như cũ.
  Future<void> setAccepting(MockVenue v, bool on) async {
    final old = v.accepting;
    v.accepting = on;
    notifyListeners();
    MockData.notifyAdmin();
    try {
      await _service.setAccepting(v.id, on);
    } catch (e) {
      v.accepting = old;
      notifyListeners();
      MockData.notifyAdmin();
      rethrow;
    }
  }

  void _set(List<MockVenue> list) {
    list.sort((a, b) => a.name.compareTo(b.name));
    venues = list;
    MockData.venues
      ..clear()
      ..addAll(list);
    MockData.notifyAdmin();
  }
}