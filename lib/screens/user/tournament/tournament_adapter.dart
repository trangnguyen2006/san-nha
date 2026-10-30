import '../../../mock/mock_data.dart';
import '../../../models/tournament.dart';
import '../../../models/venue.dart';
import '../venue/venue_adapter.dart';

/// TẠM THỜI: đổi Tournament (API) sang MockTournament để dùng lại
/// TournamentCard, TournamentHero, màn thanh toán... vẫn đang nhận MockTournament.
/// Bỏ file này khi các màn chuyển hẳn sang dùng Tournament.

/// Trạng thái do server tính sẵn (open/closed/full/past), lưu theo id giải.
final Map<String, TournamentStatus> tournamentStatusById = {};

DateTime _day(String s) => DateTime.tryParse(s) ?? DateTime.now();

MockTournament toMockTournament(Tournament t) {
  tournamentStatusById[t.id] = t.status;
  return MockTournament(
    id: t.id,
    sport: sportFromCode(t.sport),
    name: t.name,
    date: _day(t.date),
    venueId: t.venueId,
    prize: t.prize,
    fee: t.fee,
    slots: t.slots,
    left: t.left,
    deadline: _day(t.deadline),
    format: t.format,
  );
}

/// Trạng thái để hiển thị: ưu tiên của server, không có thì tự tính như cũ.
TourState tourStateOf(MockTournament t) {
  final s = tournamentStatusById[t.id];
  return s == null ? t.state : TourState.values.byName(s.name);
}

/// Đưa sân thật vào MockData.venues (để t.venue tìm được sân).
void syncMockVenues(List<Venue> venues) {
  for (final v in venues) {
    final m = toMockVenue(v);
    final i = MockData.venues.indexWhere((x) => x.id == v.id);
    if (i >= 0) {
      MockData.venues[i] = m;
    } else {
      MockData.venues.add(m);
    }
  }
}

/// Đưa giải thật vào MockData.tournaments (màn thanh toán tìm giải theo id).
/// Trả về danh sách giải thật đã chuyển đổi.
List<MockTournament> syncMockTournaments(List<Tournament> list) {
  final venueIds = {for (final v in MockData.venues) v.id};
  final result = <MockTournament>[];
  for (final t in list) {
    if (!venueIds.contains(t.venueId)) continue; // sân không tồn tại thì bỏ qua
    final m = toMockTournament(t);
    final i = MockData.tournaments.indexWhere((x) => x.id == t.id);
    if (i >= 0) {
      MockData.tournaments[i] = m;
    } else {
      MockData.tournaments.add(m);
    }
    result.add(m);
  }
  MockData.notifyAdmin(); return result;
}
