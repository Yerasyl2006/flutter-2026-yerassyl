import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.store);
  final SecureStore store;
  @override
  Future<bool> hasSession() async => await store.read() != null;
  @override
  Future<void> signIn(String email, String password) async {
    if (password.length < 6 || !email.contains('@')) {
      throw const ValidationException('Проверьте почту и пароль.');
    }
    if (password == 'error123') throw const UnauthorizedException();
    await store.write('lab2-demo-session');
  }

  @override
  Future<void> signOut() => store.clear();
}
