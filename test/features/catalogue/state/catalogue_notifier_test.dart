import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/core/state/load_state.dart';
import 'package:campus_screen/features/catalogue/data/fake_show_repository.dart';
import 'package:campus_screen/features/catalogue/data/show_page.dart';
import 'package:campus_screen/features/catalogue/state/catalogue_notifier.dart';
import '../data/controlled_show_repository.dart';
import '../../../fixtures.dart';

void main() {
  test('Catalogue loads data and empty result', () async {
    final state = CatalogueNotifier(FakeShowRepository());
    await state.load();
    expect(state.state, LoadState.data);
    await state.load('zzzzzz');
    expect(state.state, LoadState.empty);
    state.dispose();
  });
  test('Offline catalogue can retry', () async {
    final repo =
        FakeShowRepository()..nextError = const NoConnectionException();
    final state = CatalogueNotifier(repo);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    await state.load();
    expect(state.state, LoadState.data);
    state.dispose();
  });
  testWidgets('Debounce sends only the final query', (tester) async {
    final repository = ControlledShowRepository(
      (q) async => const ShowPage([]),
    );
    final state = CatalogueNotifier(repository);
    state.search('s');
    await tester.pump(const Duration(milliseconds: 200));
    state.search('sherlock');
    await tester.pump(const Duration(milliseconds: 399));
    expect(repository.calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(repository.calls, ['sherlock']);
    state.dispose();
  });
  test('Late response cannot replace a newer query', () async {
    final old = Completer<ShowPage>();
    final state = CatalogueNotifier(
      ControlledShowRepository(
        (q) =>
            q == 'old'
                ? old.future
                : Future.value(ShowPage([sampleShow.copyWith(name: 'New')])),
      ),
    );
    final pending = state.load('old');
    await state.load('new');
    old.complete(ShowPage([sampleShow]));
    await pending;
    expect(state.items.single.name, 'New');
    state.dispose();
  });
  test('Pending response after dispose is ignored', () async {
    final response = Completer<ShowPage>();
    final state = CatalogueNotifier(
      ControlledShowRepository((q) => response.future),
    );
    final pending = state.load();
    state.dispose();
    response.complete(ShowPage([sampleShow]));
    await pending;
  });
  test('New query clears stale metadata', () async {
    var calls = 0;
    final state = CatalogueNotifier(
      ControlledShowRepository((q) async {
        if (calls++ == 0) {
          return ShowPage([sampleShow], stale: true, savedAt: DateTime(2026));
        }
        throw const NoConnectionException();
      }),
    );
    await state.load('old');
    expect(state.stale, isTrue);
    await state.load('new');
    expect(state.stale, isFalse);
    expect(state.savedAt, isNull);
    state.dispose();
  });
}
