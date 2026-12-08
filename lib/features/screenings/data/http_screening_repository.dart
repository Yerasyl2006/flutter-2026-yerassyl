import '../../../core/api/api_client.dart';
import '../../../core/state/parse_response.dart';
import '../models/screening.dart';
import 'screening_repository.dart';

class HttpScreeningRepository implements ScreeningRepository {
  HttpScreeningRepository(this.api, this.prefix);
  final ApiClient api;
  final String prefix;
  String get path => '$prefix/screenings';
  Screening _parse(Object? raw) => parseResponse(
    'Screening',
    () => Screening.fromJson(raw as Map<String, dynamic>),
  );
  @override
  Future<List<Screening>> getAll() async {
    final raw = await api.send('GET', path);
    return parseResponse(
      'Screening.items',
      () => List.unmodifiable((raw as List).map(_parse)),
    );
  }

  @override
  Future<Screening> getById(String id) async =>
      _parse(await api.send('GET', '$path/$id'));
  @override
  Future<Screening> create(Screening item) async => _parse(
    await api.send(
      'POST',
      path,
      body: item.toJson()..remove('id'),
      expected: {201},
    ),
  );
  @override
  Future<Screening> update(Screening item) async =>
      _parse(await api.send('PUT', '$path/${item.id}', body: item.toJson()));
  @override
  Future<void> delete(String id) async {
    await api.send('DELETE', '$path/$id', expected: {200, 204});
  }
}
