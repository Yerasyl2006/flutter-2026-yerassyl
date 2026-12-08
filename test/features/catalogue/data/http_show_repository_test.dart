import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_screen/core/api/api_client.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/catalogue/data/http_show_repository.dart';
import '../../../core/storage/test_store.dart';
import '../../../core/storage/memory_cache.dart';
import '../../../fixtures.dart';

void main() {
  HttpShowRepository repo(MockClient client, MemoryCache cache) =>
      HttpShowRepository(
        ApiClient(
          client,
          host: 'catalogue.example',
          secureStore: TestStore(),
          authenticated: false,
        ),
        cache,
      );
  test('Server search uses q and parses wrapper', () async {
    final repository = repo(
      MockClient((request) async {
        expect(request.url.path, '/search/shows');
        expect(request.url.queryParameters['q'], 'Sherlock');
        return http.Response(
          jsonEncode([
            {'score': 1, 'show': sampleShow.toJson()},
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      MemoryCache(),
    );
    expect((await repository.search('Sherlock')).items.single.id, 1);
  });
  test('Only matching query uses last good cache offline', () async {
    final cache = MemoryCache();
    await cache.write('dome', [sampleShow.toJson()]);
    final repository = repo(
      MockClient((_) async => throw const SocketException('offline')),
      cache,
    );
    expect((await repository.search('dome')).stale, isTrue);
    await expectLater(
      repository.search('other'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('404 search is empty', () async {
    expect(
      (await repo(
        MockClient((_) async => http.Response('{}', 404)),
        MemoryCache(),
      ).search('none')).items,
      isEmpty,
    );
  });
  test('Bad field is wrapped with exact path', () async {
    await expectLater(
      repo(
        MockClient(
          (_) async => http.Response(
            jsonEncode([
              {...sampleShow.toJson(), 'name': 2},
            ]),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
        MemoryCache(),
      ).search(''),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('Show.name'),
        ),
      ),
    );
  });
}
