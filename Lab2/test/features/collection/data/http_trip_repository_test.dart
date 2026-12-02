import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripfolio/core/api/api_client.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/core/storage/secure_store.dart';
import 'package:tripfolio/features/collection/data/http_trip_repository.dart';

void main() {
  ApiClient api(Future<http.Response> Function(http.Request) handler) =>
      ApiClient(
        MockClient(handler),
        host: 'example.org',
        secureStore: const SecureStore(FlutterSecureStorage()),
        authenticated: false,
      );

  test('HTTP trip parser maps bad fields to BadResponse', () async {
    final repository = HttpTripRepository(
      api((_) async => http.Response('[{"id":"1"}]', 200)),
      '/api/v1',
    );
    await expectLater(
      repository.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'context',
          contains('Trip'),
        ),
      ),
    );
  });

  test('Bad response includes the exact Trip date field', () async {
    final json = {
      'id': '1',
      'countryCode': 'JP',
      'countryName': 'Japan',
      'startDate': 'broken',
      'endDate': '2027-01-02',
      'budget': 1,
    };
    final repository = HttpTripRepository(
      api((_) async => http.Response(jsonEncode([json]), 200)),
      '/api/v1',
    );
    await expectLater(
      repository.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('Trip.startDate'),
        ),
      ),
    );
  });
  test('Bad response includes the exact Trip budget field', () async {
    final json = {
      'id': '1',
      'countryCode': 'JP',
      'countryName': 'Japan',
      'startDate': '2027-01-01',
      'endDate': '2027-01-02',
      'budget': 'wrong',
    };
    final repository = HttpTripRepository(
      api((_) async => http.Response(jsonEncode([json]), 200)),
      '/api/v1',
    );
    await expectLater(
      repository.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'field',
          contains('Trip.budget'),
        ),
      ),
    );
  });
}
