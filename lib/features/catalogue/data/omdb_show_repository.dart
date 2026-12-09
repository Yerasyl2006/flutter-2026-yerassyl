import 'dart:io';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/parse_response.dart';
import '../../../core/storage/json_cache.dart';
import '../models/show_item.dart';
import 'show_page.dart';
import 'show_repository.dart';

class OmdbShowRepository implements ShowRepository {
  OmdbShowRepository(this.api, this.cache, {required this.apiKey});
  final ApiClient api;
  final JsonCache cache;
  final String apiKey;
  Future<Map<String, dynamic>> _request(Map<String, String> query) async {
    if (apiKey.isEmpty) {
      throw const ValidationException(
        'Укажите ключ OMDb в локальном env/omdb.local.json. См. README.',
      );
    }
    try {
      final raw = await api.send(
        'GET',
        '/',
        query: {'apikey': apiKey, ...query},
      );
      return parseResponse('OMDb', () {
        final data = raw as Map<String, dynamic>;
        if (data['Response'] != 'True' && data['Response'] != 'False') {
          throw const FormatException('OMDb.Response: неверный тип');
        }
        return data;
      });
    } on UnauthorizedException {
      throw const ValidationException(
        'Ключ OMDb не принят сервером. Проверьте локальную конфигурацию.',
      );
    }
  }

  void _failure(Map<String, dynamic> data) {
    final error = (data['Error'] as String? ?? '').toLowerCase();
    if (error.contains('not found') ||
        error.contains('getting data') ||
        error.contains('incorrect imdb')) {
      throw const NotFoundException();
    }
    if (error.contains('limit')) {
      throw const ValidationException(
        'Лимит запросов OMDb исчерпан. Попробуйте позже.',
      );
    }
    if (error.contains('too many')) {
      throw const ValidationException(
        'Слишком много результатов. Уточните название.',
      );
    }
    throw const ValidationException(
      'OMDb отклонил запрос. Проверьте название и API-ключ.',
    );
  }

  List<ShowItem> _cached(Object? raw) => parseResponse(
    'OMDb.cache',
    () => List.unmodifiable(
      (raw as List).map((e) => ShowItem.fromJson(e as Map<String, dynamic>)),
    ),
  );
  @override
  Future<ShowPage> search(String query) async {
    final q = query.trim();
    final cacheKey = 'omdb:$q';
    try {
      final data = await _request({'s': q.isEmpty ? 'Batman' : q, 'page': '1'});
      if (data['Response'] == 'False') _failure(data);
      final items = parseResponse(
        'OMDb.Search',
        () => List<ShowItem>.unmodifiable(
          (data['Search'] as List).map(
            (e) => ShowItem.fromOmdb(e as Map<String, dynamic>),
          ),
        ),
      );
      try {
        await cache.write(cacheKey, items.map((e) => e.toJson()).toList());
      } on FileSystemException {
        /* A cache write failure must not hide a valid API response. */
      }
      return ShowPage(items);
    } on NotFoundException {
      return const ShowPage([]);
    } on NoConnectionException {
      final saved = await cache.read(cacheKey);
      if (saved == null) rethrow;
      return parseResponse(
        'OMDb.cache',
        () => ShowPage(
          _cached(saved['items']),
          stale: true,
          savedAt: DateTime.parse(saved['savedAt'] as String),
        ),
      );
    }
  }

  @override
  Future<ShowItem> getById(int id) async {
    try {
      final data = await _request({
        'i': 'tt${id.toString().padLeft(7, '0')}',
        'plot': 'full',
      });
      if (data['Response'] == 'False') _failure(data);
      return parseResponse('OMDb.movie', () => ShowItem.fromOmdb(data));
    } on NoConnectionException {
      final saved = await cache.read();
      if (saved == null || !(saved['query'] as String).startsWith('omdb:')) {
        rethrow;
      }
      final matches = _cached(saved['items']).where((e) => e.id == id);
      if (matches.isEmpty) rethrow;
      return matches.first;
    }
  }
}
