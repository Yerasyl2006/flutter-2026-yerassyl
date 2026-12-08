import 'dart:async';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_screen/core/api/api_client.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import '../storage/test_store.dart';

void main() {
  ApiClient api(
    MockClient client, {
    bool authenticated = true,
    Future<void> Function()? expire,
    Duration timeout = const Duration(seconds: 10),
  }) => ApiClient(
    client,
    host: 'test.example',
    secureStore: TestStore()..token = 'session',
    authenticated: authenticated,
    onUnauthorized: expire,
    timeout: timeout,
  );
  test('HTTPS, JSON and auth header', () async {
    expect(
      await api(
        MockClient((req) async {
          expect(req.url.scheme, 'https');
          expect(req.headers['Authorization'], 'Bearer session');
          expect(req.body, '{"x":1}');
          return http.Response('{"id":1}', 201);
        }),
      ).send('POST', '/screenings', body: {'x': 1}, expected: {201}),
      {'id': 1},
    );
  });
  test('Public request omits token', () async {
    await api(
      MockClient((req) async {
        expect(req.headers.containsKey('Authorization'), isFalse);
        return http.Response('[]', 200);
      }),
      authenticated: false,
    ).send('GET', '/shows');
  });
  test('401 expires the session', () async {
    var expired = false;
    await expectLater(
      api(
        MockClient((_) async => http.Response('{}', 401)),
        expire: () async {
          expired = true;
        },
      ).send('GET', '/screenings'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(expired, isTrue);
  });
  test(
    '404 mapping',
    () => expectLater(
      api(MockClient((_) async => http.Response('{}', 404))).send('GET', '/x'),
      throwsA(isA<NotFoundException>()),
    ),
  );
  test(
    '503 mapping preserves status',
    () => expectLater(
      api(MockClient((_) async => http.Response('{}', 503))).send('GET', '/x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
    ),
  );
  test(
    'Socket mapping',
    () => expectLater(
      api(
        MockClient((_) async => throw const SocketException('offline')),
      ).send('GET', '/x'),
      throwsA(isA<NoConnectionException>()),
    ),
  );
  test(
    'Timeout mapping',
    () => expectLater(
      api(
        MockClient((_) => Completer<http.Response>().future),
        timeout: const Duration(milliseconds: 5),
      ).send('GET', '/x'),
      throwsA(isA<NoConnectionException>()),
    ),
  );
  test(
    'Bad JSON mapping',
    () => expectLater(
      api(MockClient((_) async => http.Response('bad', 200))).send('GET', '/x'),
      throwsA(isA<BadResponseException>()),
    ),
  );
  test('204 deletion does not decode empty body', () async {
    expect(
      await api(
        MockClient((_) async => http.Response('', 204)),
      ).send('DELETE', '/x', expected: {200, 204}),
      isNull,
    );
  });
}
