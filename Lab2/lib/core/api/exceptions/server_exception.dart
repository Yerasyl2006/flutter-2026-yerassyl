part of '../api_exception.dart';

final class ServerException extends ApiException {
  const ServerException(this.status)
    : super('Сервер временно недоступен ($status).');
  final int status;
}
