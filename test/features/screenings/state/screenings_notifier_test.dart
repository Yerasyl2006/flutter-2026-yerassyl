import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/core/state/load_state.dart';
import 'package:campus_screen/features/catalogue/data/fake_show_repository.dart';
import 'package:campus_screen/features/screenings/data/fake_screening_repository.dart';
import 'package:campus_screen/features/screenings/state/screenings_notifier.dart';
import '../data/controlled_screening_repository.dart';
import '../../../fixtures.dart';

void main() {
  test('CRUD reloads authoritative answer', () async {
    final state = ScreeningsNotifier(
      FakeScreeningRepository(),
      FakeShowRepository(),
    );
    await state.load();
    expect(state.state, LoadState.empty);
    final saved = await state.save(meeting());
    expect(state.count, 1);
    final id = saved?.id ?? '';
    await state.save(meeting(id: id).copyWith(budget: 12000));
    expect(state.items.single.budget, 12000);
    expect(await state.remove(id), isTrue);
    expect(state.count, 0);
    state.dispose();
  });
  test('Collection exposes offline and can retry', () async {
    final repo = FakeScreeningRepository();
    await repo.create(meeting());
    final state = ScreeningsNotifier(repo, FakeShowRepository());
    await state.load();
    repo.nextError = const NoConnectionException();
    await state.load();
    expect(state.state, LoadState.error);
    expect(state.error, isA<NoConnectionException>());
    await state.load();
    expect(state.state, LoadState.data);
    state.dispose();
  });
  test('Filter and date sort preserve repository order', () async {
    final repo = FakeScreeningRepository();
    await repo.create(meeting(start: DateTime(2027, 2), status: 'completed'));
    await repo.create(meeting(start: DateTime(2027, 1)));
    final state = ScreeningsNotifier(repo, FakeShowRepository());
    await state.load();
    expect(state.items.first.status, 'planned');
    expect((await repo.getAll()).first.status, 'completed');
    state.setFilter('completed');
    expect(state.items.length, 1);
    expect(state.count, 2);
    state.dispose();
  });
  test('Duplicate save sends one request', () async {
    final repo = ControlledScreeningRepository()..gate = Completer<void>();
    final state = ScreeningsNotifier(repo, FakeShowRepository());
    final first = state.save(meeting());
    await Future<void>.delayed(Duration.zero);
    expect(state.busy, isTrue);
    expect(await state.save(meeting()), isNull);
    expect(repo.creates, 1);
    repo.gate?.complete();
    await first;
    expect(state.count, 1);
    expect(state.busy, isFalse);
    state.dispose();
  });
  test('Program reads both resources', () async {
    final repo = FakeScreeningRepository();
    final saved = await repo.create(meeting());
    final state = ScreeningsNotifier(repo, FakeShowRepository());
    final result = await state.program(saved.id);
    expect(result.show.name, sampleShow.name);
    expect(result.screening.id, saved.id);
    state.dispose();
  });
}
