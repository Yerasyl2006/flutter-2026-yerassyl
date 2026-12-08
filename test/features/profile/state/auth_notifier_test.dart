import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/profile/data/fake_session_repository.dart';
import 'package:campus_screen/features/profile/state/auth_notifier.dart';
import '../../../core/storage/test_store.dart';

void main() {
  test('Login persists and logout clears session', () async {
    final store = TestStore();
    final repo = FakeSessionRepository(store);
    final auth = AuthNotifier(repo);
    await auth.login('student@example.com', 'screen123');
    expect(auth.signedIn, isTrue);
    expect(await FakeSessionRepository(store).hasSession(), isTrue);
    await auth.logout();
    expect(store.token, isNull);
    auth.dispose();
  });
  test('Rejection leaves gate closed', () async {
    final auth = AuthNotifier(FakeSessionRepository(TestStore()));
    await auth.login('student@example.com', 'error123');
    expect(auth.signedIn, isFalse);
    expect(auth.error, isA<UnauthorizedException>());
    auth.dispose();
  });
  test('Expiry clears persisted token', () async {
    final store = TestStore()..token = 'old';
    final auth = AuthNotifier(FakeSessionRepository(store), signedIn: true);
    await auth.expire();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
    auth.dispose();
  });
}
