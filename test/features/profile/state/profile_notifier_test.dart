import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/core/state/load_state.dart';
import 'package:campus_screen/features/profile/data/fake_profile_repository.dart';
import 'package:campus_screen/features/profile/state/profile_notifier.dart';

void main() {
  test('Profile loads data and saves preferences', () async {
    final repo = FakeProfileRepository();
    final state = ProfileNotifier(repo);
    await state.load();
    expect(state.state, LoadState.data);
    expect(
      await state.save(state.profile.copyWith(name: 'Club', dark: true)),
      isTrue,
    );
    expect((await repo.load()).name, 'Club');
    state.dispose();
  });
  test('Profile exposes offline failure and recovers', () async {
    final repo =
        FakeProfileRepository()..nextError = const NoConnectionException();
    final state = ProfileNotifier(repo);
    await state.load();
    expect(state.state, LoadState.error);
    await state.load();
    expect(state.state, LoadState.data);
    state.dispose();
  });
  test('Failed save preserves prior settings', () async {
    final repo =
        FakeProfileRepository()..nextError = const ValidationException('full');
    final state = ProfileNotifier(repo);
    expect(await state.save(state.profile.copyWith(name: 'Changed')), isFalse);
    expect(state.profile.name, 'Мой киноклуб');
    state.dispose();
  });
  test('Startup settings error is visible and Retry recovers', () async {
    final state = ProfileNotifier(
      FakeProfileRepository(),
      initialError: const BadResponseException('ClubProfile.dark'),
    );
    expect(state.state, LoadState.error);
    expect(state.error, isA<BadResponseException>());
    await state.load();
    expect(state.state, LoadState.data);
    expect(state.error, isNull);
    state.dispose();
  });
}
