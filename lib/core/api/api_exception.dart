part 'exceptions/no_connection_exception.dart';
part 'exceptions/unauthorized_exception.dart';
part 'exceptions/not_found_exception.dart';
part 'exceptions/validation_exception.dart';
part 'exceptions/server_exception.dart';
part 'exceptions/bad_response_exception.dart';

sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
