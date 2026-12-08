import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'session_repository.dart';

class FakeSessionRepository implements SessionRepository {
  FakeSessionRepository(this.store);
  final SecureStore store;
  @override
  Future<bool> hasSession() async => await store.read() != null;
  @override
  Future<void> login(String email, String password) async {
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) ||
        password.length < 6) {
      throw const ValidationException('Проверьте почту и пароль.');
    }
    if (password == 'error123') throw const UnauthorizedException();
    await store.write('campus-screen-demo-session');
  }

  @override
  Future<void> logout() => store.clear();
}
