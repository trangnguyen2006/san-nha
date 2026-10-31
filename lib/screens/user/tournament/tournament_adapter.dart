import '../../../mock/mock_data.dart';
import '../../../models/tournament.dart';
import '../../../models/venue.dart';
import '../../../services/venue_service.dart';
import '../venue/venue_adapter.dart';

/// Hàm phụ cho các màn giải đấu (Module B + D của Trang).
/// Dữ liệu luôn là Tournament / Venue lấy từ API, không đọc MockData.
/// Chỉ dùng kiểu enum Sport / TourState vì các widget chung (chip môn, nhãn
/// trạng thái, hình sân) đang nhận kiểu đó.

/// Môn của giải theo enum UI.
Sport sportOf(Tournament t) => sportFromCode(t.sport);

/// Trạng thái giải do server tính sẵn -> enum của nhãn TourStateBadge.
TourState tourStateOf(Tournament t) => TourState.values.byName(t.status.name);

/// 'YYYY-MM-DD' -> DateTime (sai định dạng thì null).
DateTime? dayOf(String s) => s.isEmpty ? null : DateTime.tryParse(s);

/// Tải sân thật để tra sân tổ chức theo id.
Future<Map<String, Venue>> loadVenueMap() async => {
  for (final v in await VenueService().getAll()) v.id: v,
};

/// Màn Thanh toán (Module C) nhận MockTournament: tạo ngay từ giải thật,
/// không thêm vào MockData.
MockTournament toPaymentTournament(Tournament t) => MockTournament(
  id: t.id,
  sport: sportOf(t),
  name: t.name,
  date: dayOf(t.date) ?? DateTime.now(),
  venueId: t.venueId,
  prize: t.prize,
  fee: t.fee,
  slots: t.slots,
  left: t.left,
  deadline: dayOf(t.deadline) ?? DateTime.now(),
  format: t.format,
);
