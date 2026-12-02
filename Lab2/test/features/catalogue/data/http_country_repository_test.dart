import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripfolio/core/api/api_client.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/core/storage/secure_store.dart';
import 'package:tripfolio/core/storage/catalogue_cache.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';
import 'package:tripfolio/features/catalogue/data/http_country_repository.dart';

class MemoryCache extends CatalogueCache {
  Map<String, dynamic>? data;
  @override
  Future<Map<String, dynamic>?> read(String query) async =>
      data?['query'] == query ? data : null;
  @override
  Future<void> save(List<Map<String, Object?>> items, String query) async {
    data = {
      'query': query,
      'items': items,
      'savedAt': '2026-11-30T00:00:00.000',
    };
  }
}

void main() {
  ApiClient api(Future<http.Response> Function(http.Request) handler) =>
      ApiClient(
        MockClient(handler),
        host: 'example.org',
        secureStore: const SecureStore(FlutterSecureStorage()),
        authenticated: false,
      );

  test(
    'Offline catalogue returns matching cached query and stale flag',
    () async {
      final cache = MemoryCache();
      await cache.save([
        FakeCountryRepository.countries.first.toJson(),
      ], 'Kazakhstan');
      final repository = HttpCountryRepository(
        api((_) async => throw http.ClientException('offline')),
        cache,
      );
      final result = await repository.search('Kazakhstan');
      expect(result.stale, isTrue);
      expect(result.items.single.code, 'KZ');
      expect(result.savedAt, DateTime(2026, 11, 30));
    },
  );
  test('Offline catalogue never uses another search cache', () async {
    final cache = MemoryCache();
    await cache.save([
      FakeCountryRepository.countries.first.toJson(),
    ], 'Kazakhstan');
    final repository = HttpCountryRepository(
      api((_) async => throw http.ClientException('offline')),
      cache,
    );
    await expectLater(
      repository.search('Japan'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('Catalogue malformed field reports model context', () async {
    final repository = HttpCountryRepository(
      api((_) async => http.Response('[{"name":42}]', 200)),
      MemoryCache(),
    );
    await expectLater(
      repository.search(''),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'context',
          contains('Country'),
        ),
      ),
    );
  });
  test('Catalogue starts at documented /countries endpoint', () async {
    final repository = HttpCountryRepository(
      api((request) async {
        expect(request.url.path, '/countries');
        return http.Response('[]', 200);
      }),
      MemoryCache(),
    );
    expect((await repository.search('')).items, isEmpty);
  });

  test('Bad response includes the exact Country field', () async {
    final json =
        FakeCountryRepository.countries.first.toJson()..['population'] = 'many';
    final repository = HttpCountryRepository(
      api((_) async => http.Response(jsonEncode([json]), 200)),
      MemoryCache(),
    );
    await expectLater(
      repository.search(''),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('Country.population'),
        ),
      ),
    );
  });
  test('Bad nested response includes the exact flags field', () async {
    final json =
        FakeCountryRepository.countries.first.toJson()
          ..['flags'] = {'png': 12, 'svg': ''};
    final repository = HttpCountryRepository(
      api((_) async => http.Response(jsonEncode([json]), 200)),
      MemoryCache(),
    );
    await expectLater(
      repository.search(''),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('Country.flags.png'),
        ),
      ),
    );
  });
}
