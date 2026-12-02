import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this.api, this.basePath);
  final ApiClient api;
  final String basePath;
  String get path => '$basePath/trips';
  Trip _parse(Object? raw) {
    try {
      return Trip.fromJson(raw as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('Trip: неверный тип поля: $e');
    } on FormatException catch (e) {
      throw BadResponseException('Trip: неверная дата: $e');
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    final raw = await api.send('GET', path);
    if (raw is! List) {
      throw const BadResponseException('Trip.items: ожидается массив.');
    }
    return List.unmodifiable(raw.map(_parse));
  }

  @override
  Future<Trip> getById(String id) async =>
      _parse(await api.send('GET', '$path/$id'));
  @override
  Future<Trip> create(Trip trip) async {
    final body = trip.toJson()..remove('id');
    return _parse(await api.send('POST', path, body: body, expected: {201}));
  }

  @override
  Future<Trip> update(Trip trip) async =>
      _parse(await api.send('PUT', '$path/${trip.id}', body: trip.toJson()));
  @override
  Future<void> delete(String id) async {
    await api.send('DELETE', '$path/$id', expected: {200, 204});
  }
}
