import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this.client, {
    required this.host,
    required this.secureStore,
    this.authenticated = true,
    this.onUnauthorized,
    this.allowHttp = false,
    this.timeout = const Duration(seconds: 10),
  });
  final http.Client client;
  final String host;
  final SecureStore secureStore;
  final bool authenticated;
  final Future<void> Function()? onUnauthorized;
  final bool allowHttp;
  final Duration timeout;
  Future<Object?> send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> expected = const {200},
  }) => _send(method, path, query: query, body: body, expected: expected);
  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    Set<int> expected = const {200},
  }) async {
    if (host.isEmpty) {
      throw const ValidationException(
        'Настройте API_HOST для сервера поездок. См. README.',
      );
    }
    final request = http.Request(
      method,
      allowHttp && kDebugMode
          ? Uri.http(host, path, query)
          : Uri.https(host, path, query),
    );
    request.headers['Content-Type'] = 'application/json';
    if (authenticated) {
      final token = await secureStore.read();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) request.body = jsonEncode(body);
    final watch = Stopwatch()..start();
    int? status;
    try {
      final response = await (() async =>
              http.Response.fromStream(await client.send(request)))()
          .timeout(timeout);
      status = response.statusCode;
      if (status == 401 && authenticated) await onUnauthorized?.call();
      _check(response.statusCode);
      if (!expected.contains(response.statusCode)) {
        throw BadResponseException(
          'Неожиданный HTTP ${response.statusCode} для $method $path',
        );
      }
      if (response.statusCode == 204 || response.body.isEmpty) return null;
      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (kDebugMode) {
        developer.log(
          '$method $path ${status ?? "offline"} ${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('Ответ сервера не является JSON.');
    }
  }

  void _check(int code) {
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    if (code >= 400) throw ValidationException('Запрос отклонён: HTTP $code');
  }
}
