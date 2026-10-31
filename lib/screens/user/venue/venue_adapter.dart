import '../../../core/booking_rules.dart';
import '../../../core/formatters.dart';
import '../../../mock/mock_data.dart';
import '../../../models/venue.dart';

/// Các màn của Trang luôn giữ dữ liệu sân là Venue (API).
/// toMockVenue chỉ dùng ở chỗ giao với widget / màn của bạn khác còn nhận
/// MockVenue (VenuePhotoCard dùng chung với admin sân, BookingScreen, priceRowsOf).
/// Bỏ hàm này khi các chỗ đó chuyển sang nhận Venue.

/// Ảnh của từng sân (MockVenue không có chỗ chứa ảnh nên để riêng ở đây).
final Map<String, List<String>> venueImagesById = {};

/// Tọa độ của từng sân (dùng để chỉ đường).
final Map<String, ({double lat, double lng})> venueLocationById = {};

/// Mã môn của API -> enum Sport của UI.
Sport sportFromCode(String code) {
  switch (code) {
    case 'pb':
      return Sport.pickleball;
    case 'bd':
      return Sport.football;
    case 'tn':
      return Sport.tennis;
    case 'cl':
    default:
      return Sport.badminton;
  }
}

MockVenue toMockVenue(Venue v) {
  venueImagesById[v.id] = v.images;
  if (v.lat != null && v.lng != null) {
    venueLocationById[v.id] = (lat: v.lat!, lng: v.lng!);
  }
  return MockVenue(
    id: v.id,
    name: v.name,
    sport: sportFromCode(v.sport),
    street: v.street,
    ward: v.ward,
    phone: v.phone,
    courts: v.courts,
    priceWeekday: v.prices.weekday,
    priceWeekend: v.prices.weekend,
    priceHoliday: v.prices.holiday,
    priceFixed: v.prices.fixed,
    accepting: v.accepting,
  );
}

/// Giờ mở cửa theo quy tắc đặt sân (05:00 – 22:00), giống server.
final String venueHoursText =
    '${openHour.toString().padLeft(2, '0')}:00 – ${closeHour.toString().padLeft(2, '0')}:00';

/// Người dùng gõ quận / huyện (TP.HCM đã bỏ cấp quận, huyện từ 01/07/2025).
bool isDistrictQuery(String q) {
  final n = normalizeVi(q).trim();
  return RegExp(r'(^|\s)(quan|huyen)(\s|$|\d)').hasMatch(n) ||
      RegExp(r'(^|\s)q\.?\s?\d+').hasMatch(n);
}

/// Vài giá trị hiển thị tính từ Venue (API).
extension VenueView on Venue {
  /// Môn theo enum UI (màu ghim, nhãn môn, chip lọc).
  Sport get uiSport => sportFromCode(sport);

  /// "Số nhà đường, Phường".
  String get address => '$street, $ward';
}
