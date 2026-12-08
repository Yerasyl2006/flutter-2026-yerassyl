import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../core/api/api_exception.dart';
import '../data/session_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this.repository, {this.signedIn = false});
  final SessionRepository repository;
  bool signedIn, busy = false, _closed = false;
  ApiException? error;
  Future<void> login(String email, String password) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.login(email, password);
      signedIn = true;
    } on ApiException catch (e) {
      error = e;
    } on PlatformException {
      error = const ValidationException('Хранилище сессии недоступно.');
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<void> expire() async {
    signedIn = false;
    if (!_closed) notifyListeners();
    try {
      await repository.logout();
    } on PlatformException {
      error = const ValidationException('Не удалось очистить сессию.');
    }
  }

  Future<void> logout() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.logout();
      signedIn = false;
    } on PlatformException {
      error = const ValidationException('Не удалось выйти. Повторите.');
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
