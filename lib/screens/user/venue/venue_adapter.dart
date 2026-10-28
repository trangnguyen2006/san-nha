import '../../../mock/mock_data.dart';
import '../../../models/venue.dart';

/// TẠM THỜI: đổi Venue (từ API) sang MockVenue để dùng lại các widget chung
/// (VenueCard, CourtImage, BookingScreen...) vẫn đang nhận MockVenue.
/// Bỏ file này khi các widget chung chuyển sang dùng Venue.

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
