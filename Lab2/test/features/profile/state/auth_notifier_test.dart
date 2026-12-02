import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/features/profile/data/auth_repository.dart';
import 'package:tripfolio/features/profile/state/auth_notifier.dart';

class TestAuthRepository implements AuthRepository {
  ApiException? failure;
  final pending = Completer<void>();
  bool wait = false;
  int calls = 0;
  @override
  Future<bool> hasSession() async => false;
  @override
  Future<void> signIn(String email, String password) async {
    calls++;
    if (wait) await pending.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  test('Auth success and signout update state', () async {
    final state = AuthNotifier(TestAuthRepository(), false);
    await state.login('a@b.com', 'travel123');
    expect(state.signedIn, isTrue);
    await state.logout();
    expect(state.signedIn, isFalse);
    state.dispose();
  });
  test('Auth offline preserves signed-out state and exposes error', () async {
    final repository =
        TestAuthRepository()..failure = const NoConnectionException();
    final state = AuthNotifier(repository, false);
    await state.login('a@b.com', 'travel123');
    expect(state.error, isA<NoConnectionException>());
    expect(state.signedIn, isFalse);
    expect(state.busy, isFalse);
    state.dispose();
  });
  test('Double login submits only one request', () async {
    final repository = TestAuthRepository()..wait = true;
    final state = AuthNotifier(repository, false);
    final first = state.login('a@b.com', 'travel123');
    await state.login('a@b.com', 'travel123');
    expect(repository.calls, 1);
    expect(state.busy, isTrue);
    repository.pending.complete();
    await first;
    expect(state.busy, isFalse);
    state.dispose();
  });
}
