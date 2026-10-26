import '../core/dates.dart';
import '../models/tournament.dart';
import 'api_client.dart';

/// API giải đấu.
class TournamentService {
  final _api = ApiClient.instance;

  /// Khách: giải chưa diễn ra. GET /tournaments
  Future<List<Tournament>> getUpcoming() async =>
      asList(await _api.get('/tournaments')).map(Tournament.fromJson).toList();

  /// Admin: tất cả giải. GET /tournaments?all=1
  Future<List<Tournament>> getAll() async =>
      asList(await _api.get('/tournaments', query: {'all': '1'}))
          .map(Tournament.fromJson)
          .toList();

  /// GET /tournaments/:id
  Future<Tournament> getOne(String id) async =>
      Tournament.fromJson(asMap(await _api.get('/tournaments/$id')));

  /// Admin: POST /tournaments
  Future<Tournament> create({
    required String name,
    required String sport,
    required String venueId,
    required DateTime date,
    required DateTime deadline,
    required String prize,
    required int fee,
    required int slots,
    required String format,
  }) async =>
      Tournament.fromJson(asMap(await _api.post(
        '/tournaments',
        auth: true,
        body: {
          'name': name,
          'sport': sport,
          'venueId': venueId,
          'date': dayKey(date),
          'deadline': dayKey(deadline),
          'prize': prize,
          'fee': fee,
          'slots': slots,
          'format': format,
        },
      )));
}
