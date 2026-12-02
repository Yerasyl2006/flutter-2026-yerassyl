import '../storage/memory_secure_store.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tripfolio/core/api/api_client.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/core/storage/secure_store.dart';

void main() {
  ApiClient api(
    Future<http.Response> Function(http.Request) handler, {
    Duration timeout = const Duration(seconds: 10),
  }) => ApiClient(
    MockClient(handler),
    host: 'example.org',
    secureStore: const SecureStore(FlutterSecureStorage()),
    authenticated: false,
    timeout: timeout,
  );
  test('404 maps to NotFound', () async {
    await expectLater(
      api((_) async => http.Response('{}', 404)).send('GET', '/trips'),
      throwsA(isA<NotFoundException>()),
    );
  });
  test('500 maps to ServerException with status', () async {
    await expectLater(
      api((_) async => http.Response('{}', 500)).send('GET', '/trips'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });
  test('401 maps to Unauthorized', () async {
    await expectLater(
      api((_) async => http.Response('{}', 401)).send('GET', '/trips'),
      throwsA(isA<UnauthorizedException>()),
    );
  });
  test('400 maps to ValidationException', () async {
    await expectLater(
      api((_) async => http.Response('{}', 400)).send('GET', '/trips'),
      throwsA(isA<ValidationException>()),
    );
  });
  test('SocketException maps to NoConnection', () async {
    await expectLater(
      api(
        (_) async => throw const SocketException('offline'),
      ).send('GET', '/trips'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('Malformed JSON maps to BadResponse', () async {
    await expectLater(
      api((_) async => http.Response('<html>', 200)).send('GET', '/trips'),
      throwsA(isA<BadResponseException>()),
    );
  });
  test('Timeout includes waiting for response', () async {
    await expectLater(
      api(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 10),
      ).send('GET', '/trips'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  test('Create sends JSON and accepts 201', () async {
    final client = api((request) async {
      expect(request.method, 'POST');
      expect(request.url.scheme, 'https');
      expect(request.headers['Content-Type'], contains('application/json'));
      expect(request.body, '{"name":"Japan"}');
      return http.Response('{"id":"1"}', 201);
    });
    expect(
      await client.send(
        'POST',
        '/trips',
        body: {'name': 'Japan'},
        expected: {201},
      ),
      {'id': '1'},
    );
  });
  test(
    'Delete accepts empty 204',
    () async => expect(
      await api(
        (_) async => http.Response('', 204),
      ).send('DELETE', '/trips/1', expected: {204}),
      isNull,
    ),
  );

  test('Bearer token is added only by the authenticated API client', () async {
    final store = MemorySecureStore()..token = 'test-session';
    final client = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer test-session');
      return http.Response('{}', 200);
    });
    await ApiClient(
      client,
      host: 'example.org',
      secureStore: store,
    ).send('GET', '/trips');
  });
  test('Public API client does not forward the stored token', () async {
    final store = MemorySecureStore()..token = 'test-session';
    final client = MockClient((request) async {
      expect(request.headers.containsKey('Authorization'), isFalse);
      return http.Response('[]', 200);
    });
    await ApiClient(
      client,
      host: 'example.org',
      secureStore: store,
      authenticated: false,
    ).send('GET', '/countries');
  });
}
