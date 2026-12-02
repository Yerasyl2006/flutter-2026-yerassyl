import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this.repository, this.signedIn);
  final AuthRepository repository;
  bool signedIn, busy = false;
  ApiException? error;
  Future<void> login(String email, String password) async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.signIn(email, password);
      signedIn = true;
    } on ApiException catch (e) {
      error = e;
    } on PlatformException {
      error = const ValidationException('Защищённое хранилище недоступно.');
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await repository.signOut();
      signedIn = false;
    } on PlatformException {
      error = const ValidationException(
        'Не удалось завершить сессию. Повторите.',
      );
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
