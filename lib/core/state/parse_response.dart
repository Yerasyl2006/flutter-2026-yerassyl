import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import '../api/api_exception.dart';

T parseResponse<T>(String resource, T Function() parse) {
  try {
    return parse();
  } on FormatException catch (error) {
    if (kDebugMode) developer.log('$resource: $error', name: 'json');
    throw BadResponseException('$resource: $error');
  } on TypeError catch (error) {
    if (kDebugMode) developer.log('$resource: $error', name: 'json');
    throw BadResponseException('$resource: $error');
  }
}
