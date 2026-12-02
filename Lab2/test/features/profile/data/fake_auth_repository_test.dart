import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/features/profile/data/fake_auth_repository.dart';
import '../../../core/storage/memory_secure_store.dart';

void main() {
  test(
    'Session survives repository recreation and signout clears it',
    () async {
      final store = MemorySecureStore();
      final repository = FakeAuthRepository(store);
      expect(await repository.hasSession(), isFalse);
      await repository.signIn('student@example.com', 'travel123');
      expect(await FakeAuthRepository(store).hasSession(), isTrue);
      await repository.signOut();
      expect(await store.read(), isNull);
      expect(await FakeAuthRepository(store).hasSession(), isFalse);
    },
  );
  test('Invalid login is rejected without storing a session', () async {
    final store = MemorySecureStore();
    final repository = FakeAuthRepository(store);
    await expectLater(
      repository.signIn('invalid', '123'),
      throwsA(isA<ValidationException>()),
    );
    expect(store.token, isNull);
  });
  test('Simulated auth failure does not create a session', () async {
    final store = MemorySecureStore();
    final repository = FakeAuthRepository(store);
    await expectLater(
      repository.signIn('student@example.com', 'error123'),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(store.token, isNull);
  });
}
