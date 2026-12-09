import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_screen/core/api/api_client.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/catalogue/data/omdb_show_repository.dart';
import 'package:campus_screen/features/catalogue/models/show_item.dart';
import '../../../core/storage/test_store.dart';
import '../../../core/storage/memory_cache.dart';
import '../../../fixtures.dart';

void main() {
  OmdbShowRepository repository(
    Future<http.Response> Function(http.Request) handler, {
    MemoryCache? cache,
    String key = 'test-key',
  }) => OmdbShowRepository(
    ApiClient(
      MockClient(handler),
      host: 'www.omdbapi.com',
      secureStore: TestStore(),
      authenticated: false,
    ),
    cache ?? MemoryCache(),
    apiKey: key,
  );
  http.Response json(Object data) => http.Response(
    jsonEncode(data),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
  test(
    'OMDb search uses HTTPS s/page and key without bearer; no detail fan-out',
    () async {
      var calls = 0;
      final repo = repository((request) async {
        calls++;
        expect(request.url.scheme, 'https');
        expect(request.url.queryParameters, {
          'apikey': 'test-key',
          's': 'Guardians',
          'page': '1',
        });
        expect(request.headers.containsKey('Authorization'), isFalse);
        return json({
          'Response': 'True',
          'Search': [omdbMovie],
        });
      });
      expect((await repo.search(' Guardians ')).items.single.id, 3896198);
      expect(calls, 1);
    },
  );
  test(
    'Detail loads full plot and preserves eight digit IMDb identifiers',
    () async {
      final repo = repository((request) async {
        expect(request.url.queryParameters['i'], 'tt12345678');
        expect(request.url.queryParameters['plot'], 'full');
        return json({...omdbMovie, 'imdbID': 'tt12345678'});
      });
      expect((await repo.getById(12345678)).rating.average, 7.6);
    },
  );
  test('Empty search uses a documented initial query', () async {
    final repo = repository((request) async {
      expect(request.url.queryParameters['s'], 'Batman');
      return json({
        'Response': 'True',
        'Search': [omdbMovie],
      });
    });
    expect((await repo.search('')).items, hasLength(1));
  });
  test(
    'Response False not found becomes empty search and gone detail',
    () async {
      final repo = repository(
        (_) async => json({'Response': 'False', 'Error': 'Movie not found!'}),
      );
      expect((await repo.search('missing')).items, isEmpty);
      await expectLater(repo.getById(1), throwsA(isA<NotFoundException>()));
    },
  );
  test('OMDb invalid key is a configuration error, not app logout', () async {
    await expectLater(
      repository((_) async => http.Response('{}', 401)).search('x'),
      throwsA(isA<ValidationException>()),
    );
    var calls = 0;
    await expectLater(
      repository((_) async {
        calls++;
        return json({});
      }, key: '').search('x'),
      throwsA(isA<ValidationException>()),
    );
    expect(calls, 0);
  });
  test('Provider quota error is visible instead of an empty list', () async {
    await expectLater(
      repository(
        (_) async =>
            json({'Response': 'False', 'Error': 'Request limit reached!'}),
      ).search('x'),
      throwsA(
        isA<ValidationException>().having(
          (e) => e.message,
          'quota',
          contains('Лимит'),
        ),
      ),
    );
  });
  test('Offline cache is namespaced by provider and exact query', () async {
    final cache = MemoryCache();
    final repo = repository(
      (_) async => throw const SocketException('offline'),
      cache: cache,
    );
    await cache.write('tvmaze:x', [sampleShow.toJson()]);
    await expectLater(repo.search('x'), throwsA(isA<NoConnectionException>()));
    await cache.write('omdb:x', [ShowItem.fromOmdb(omdbMovie).toJson()]);
    expect((await repo.search('x')).stale, isTrue);
    expect((await repo.getById(3896198)).name, omdbMovie['Title']);
    await expectLater(
      repo.search('other'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('Malformed movie identifies the OMDb field', () async {
    await expectLater(
      repository(
        (_) async => json({
          'Response': 'True',
          'Search': [
            {...omdbMovie, 'Title': 4},
          ],
        }),
      ).search('x'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('OMDb.Title'),
        ),
      ),
    );
  });
}
