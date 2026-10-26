import '../models/venue.dart';
import 'api_client.dart';

/// API sân. Màn hình chỉ gọi class này.
class VenueService {
  final _api = ApiClient.instance;

  /// GET /venues
  Future<List<Venue>> getAll() async =>
      asList(await _api.get('/venues')).map(Venue.fromJson).toList();

  /// GET /venues/:id
  Future<Venue> getOne(String id) async =>
      Venue.fromJson(asMap(await _api.get('/venues/$id')));

  /// Admin: POST /venues
  Future<Venue> create(Venue venue) async => Venue.fromJson(
      asMap(await _api.post('/venues', body: venue.toJson(), auth: true)));

  /// Admin: PUT /venues/:id
  Future<Venue> update(Venue venue) async => Venue.fromJson(asMap(
      await _api.put('/venues/${venue.id}', body: venue.toJson(), auth: true)));

  /// Admin: PATCH /venues/:id/accepting
  Future<void> setAccepting(String id, bool accepting) => _api.patch(
      '/venues/$id/accepting',
      body: {'accepting': accepting},
      auth: true);
}
