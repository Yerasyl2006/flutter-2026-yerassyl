import 'dart:io';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/parse_response.dart';
import '../../../core/storage/json_cache.dart';
import '../models/show_item.dart';
import 'show_page.dart';
import 'show_repository.dart';

class HttpShowRepository implements ShowRepository {
  HttpShowRepository(this.api, this.cache);
  final ApiClient api;
  final JsonCache cache;
  List<ShowItem> _parse(Object? raw, {bool wrapped = false}) => parseResponse(
    'Show.items',
    () => List.unmodifiable(
      (raw as List).map(
        (e) => ShowItem.fromJson(
          (wrapped ? (e as Map<String, dynamic>)['show'] : e)
              as Map<String, dynamic>,
        ),
      ),
    ),
  );
  @override
  Future<ShowPage> search(String query) async {
    final q = query.trim();
    try {
      final raw = await api.send(
        'GET',
        q.isEmpty ? '/shows' : '/search/shows',
        query: q.isEmpty ? {'page': '0'} : {'q': q},
      );
      final items = _parse(raw, wrapped: q.isNotEmpty);
      try {
        await cache.write(q, items.map((e) => e.toJson()).toList());
      } on FileSystemException {
        /* The successful network response remains usable. */
      }
      return ShowPage(items);
    } on NotFoundException {
      return const ShowPage([]);
    } on NoConnectionException {
      final saved = await cache.read(q);
      if (saved == null) rethrow;
      return parseResponse(
        'Show.cache',
        () => ShowPage(
          _parse(saved['items']),
          stale: true,
          savedAt: DateTime.parse(saved['savedAt'] as String),
        ),
      );
    }
  }

  @override
  Future<ShowItem> getById(int id) async {
    try {
      final raw = await api.send('GET', '/shows/$id');
      return parseResponse(
        'Show',
        () => ShowItem.fromJson(raw as Map<String, dynamic>),
      );
    } on NoConnectionException {
      final saved = await cache.read();
      if (saved == null) rethrow;
      final matches = _parse(saved['items']).where((e) => e.id == id);
      if (matches.isEmpty) rethrow;
      return matches.first;
    }
  }
}
