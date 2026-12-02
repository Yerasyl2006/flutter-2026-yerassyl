import '../data/controlled_country_repository.dart';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/core/state/load_state.dart';
import 'package:tripfolio/features/catalogue/data/catalogue_result.dart';
import 'package:tripfolio/features/catalogue/data/country_repository.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';
import 'package:tripfolio/features/catalogue/state/catalogue_notifier.dart';

class DelayedCountryRepository implements CountryRepository {
  final pending = Completer<CatalogueResult>();
  @override
  Future<CatalogueResult> search(String query) => pending.future;
}

void main() {
  test('Catalogue loads data', () async {
    final state = CatalogueNotifier(FakeCountryRepository());
    await state.load();
    expect(state.state, LoadState.data);
    state.dispose();
  });
  test('Catalogue reports offline error', () async {
    final fake =
        FakeCountryRepository()..nextError = const NoConnectionException();
    final state = CatalogueNotifier(fake);
    await state.load();
    expect(state.error, isA<NoConnectionException>());
    expect(state.state, LoadState.error);
    state.dispose();
  });
  test('Catalogue search can be empty', () async {
    final state = CatalogueNotifier(FakeCountryRepository());
    await state.load('no-country');
    expect(state.state, LoadState.empty);
    state.dispose();
  });
  test('Loading completion after dispose is ignored', () async {
    final repository = DelayedCountryRepository();
    final state = CatalogueNotifier(repository);
    final work = state.load();
    state.dispose();
    repository.pending.complete(const CatalogueResult([]));
    await work;
  });

  test('Repeated load during a request makes one repository call', () async {
    final repository = ControlledCountryRepository();
    final gate = Completer<CatalogueResult>();
    repository.responses.add((_) => gate.future);
    final state = CatalogueNotifier(repository);
    final first = state.load('Japan'), second = state.load('Japan');
    expect(repository.calls, 1);
    expect(state.busy, isTrue);
    gate.complete(const CatalogueResult([]));
    await Future.wait([first, second]);
    expect(state.busy, isFalse);
    state.dispose();
  });
  test('Offline banner is cleared when another query fails', () async {
    final repository = ControlledCountryRepository();
    repository.responses.add(
      (_) async => CatalogueResult(
        [FakeCountryRepository.countries.first],
        stale: true,
        savedAt: DateTime(2026),
      ),
    );
    repository.responses.add((_) async => throw const NoConnectionException());
    final state = CatalogueNotifier(repository);
    await state.load('Kazakhstan');
    expect(state.stale, isTrue);
    await state.load('Japan');
    expect(state.state, LoadState.error);
    expect(state.stale, isFalse);
    expect(state.savedAt, isNull);
    state.dispose();
  });
  test('An older query cannot replace the latest result', () async {
    final repository = ControlledCountryRepository();
    final old = Completer<CatalogueResult>();
    repository.responses.add((_) => old.future);
    repository.responses.add(
      (_) async => CatalogueResult([FakeCountryRepository.countries[2]]),
    );
    final state = CatalogueNotifier(repository);
    final first = state.load('Japan');
    await state.load('Italy');
    old.complete(CatalogueResult([FakeCountryRepository.countries[1]]));
    await first;
    expect(state.items.single.code, 'IT');
    state.dispose();
  });
}
