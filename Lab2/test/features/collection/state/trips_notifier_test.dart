import 'dart:async';
import '../data/controlled_trip_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/core/state/load_state.dart';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/models/trip.dart';
import 'package:tripfolio/features/collection/state/trips_notifier.dart';

void main() {
  test('Trips load empty collection', () async {
    final state = TripsNotifier(FakeTripRepository());
    await state.load();
    expect(state.state, LoadState.empty);
    state.dispose();
  });
  test('Trips report offline error', () async {
    final fake =
        FakeTripRepository()..nextError = const NoConnectionException();
    final state = TripsNotifier(fake);
    await state.load();
    expect(state.state, LoadState.error);
    expect(state.error, isA<NoConnectionException>());
    state.dispose();
  });
  test('Trips create update and delete reflect repository', () async {
    final state = TripsNotifier(FakeTripRepository());
    await state.load();
    final trip = Trip(
      id: '',
      countryCode: 'JP',
      countryName: 'Japan',
      startDate: DateTime(2027),
      endDate: DateTime(2027, 1, 2),
      budget: 1,
    );
    final saved = await state.save(trip);
    expect(saved, isNotNull);
    expect(state.count, 1);
    await state.save(saved!.copyWith(notes: 'Updated'));
    expect(state.items.single.notes, 'Updated');
    expect(await state.delete(saved.id), isTrue);
    expect(state.count, 0);
    state.dispose();
  });

  test('Repeated save sends one create request', () async {
    final repository =
        ControlledTripRepository()..createGate = Completer<void>();
    final state = TripsNotifier(repository);
    final trip = Trip(
      id: '',
      countryCode: 'JP',
      countryName: 'Japan',
      startDate: DateTime(2027),
      endDate: DateTime(2027, 1, 2),
      budget: 1,
    );
    final first = state.save(trip);
    expect(await state.save(trip), isNull);
    expect(repository.createCalls, 1);
    expect(state.busy, isTrue);
    repository.createGate!.complete();
    await first;
    expect(state.count, 1);
    expect(state.busy, isFalse);
    state.dispose();
  });
  test('Repeated delete sends one request and exposes progress id', () async {
    final repository = ControlledTripRepository();
    final saved = await repository.create(
      Trip(
        id: '',
        countryCode: 'JP',
        countryName: 'Japan',
        startDate: DateTime(2027),
        endDate: DateTime(2027),
        budget: 1,
      ),
    );
    final state = TripsNotifier(repository);
    await state.load();
    repository.deleteGate = Completer<void>();
    final first = state.delete(saved.id);
    expect(await state.delete(saved.id), isFalse);
    expect(repository.deleteCalls, 1);
    expect(state.deletingId, saved.id);
    repository.deleteGate!.complete();
    expect(await first, isTrue);
    expect(state.count, 0);
    expect(state.deletingId, isNull);
    state.dispose();
  });
  test('Repeated refresh shares the same getAll request', () async {
    final repository = ControlledTripRepository()..loadGate = Completer<void>();
    final state = TripsNotifier(repository);
    final first = state.load(), second = state.load();
    expect(repository.loadCalls, 1);
    repository.loadGate!.complete();
    await Future.wait([first, second]);
    state.dispose();
  });

  test(
    'Status filter selects matching items and count remains total',
    () async {
      final repository = FakeTripRepository();
      await repository.create(
        Trip(
          id: '',
          countryCode: 'JP',
          countryName: 'Japan',
          startDate: DateTime(2027),
          endDate: DateTime(2027),
          budget: 1,
          status: 'planned',
        ),
      );
      await repository.create(
        Trip(
          id: '',
          countryCode: 'IT',
          countryName: 'Italy',
          startDate: DateTime(2027),
          endDate: DateTime(2027),
          budget: 1,
          status: 'visited',
        ),
      );
      final state = TripsNotifier(repository, initialFilter: 'visited');
      await state.load();
      expect(state.items.single.countryCode, 'IT');
      expect(state.count, 2);
      state.setFilter('all');
      expect(state.items.length, 2);
      state.dispose();
    },
  );
  test('Date sorting does not mutate repository order', () async {
    final repository = FakeTripRepository();
    await repository.create(
      Trip(
        id: '',
        countryCode: 'JP',
        countryName: 'Japan',
        startDate: DateTime(2027, 3),
        endDate: DateTime(2027, 3, 2),
        budget: 1,
      ),
    );
    await repository.create(
      Trip(
        id: '',
        countryCode: 'IT',
        countryName: 'Italy',
        startDate: DateTime(2027, 1),
        endDate: DateTime(2027, 1, 2),
        budget: 1,
      ),
    );
    final state = TripsNotifier(repository);
    await state.load();
    expect(state.items.map((e) => e.countryCode), ['IT', 'JP']);
    expect((await repository.getAll()).map((e) => e.countryCode), ['JP', 'IT']);
    state.dispose();
  });
}
