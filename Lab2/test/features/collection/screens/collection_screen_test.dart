import 'dart:async';
import '../data/controlled_trip_repository.dart';
import 'package:tripfolio/features/collection/models/trip.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/screens/collection_screen.dart';
import 'package:tripfolio/features/collection/state/trips_notifier.dart';

void main() {
  testWidgets('Collection error shows Retry and recovers to empty', (
    tester,
  ) async {
    final fake =
        FakeTripRepository()..nextError = const NoConnectionException();
    final state = TripsNotifier(fake);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    expect(find.textContaining('Нет соединения'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Поездок нет.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets(
    'Delete confirmation is unique and the request shows a disabled progress state',
    (tester) async {
      final repository = ControlledTripRepository();
      await repository.create(
        Trip(
          id: '',
          countryCode: 'JP',
          countryName: 'Japan',
          startDate: DateTime(2027),
          endDate: DateTime(2027, 1, 2),
          budget: 100,
        ),
      );
      final state = TripsNotifier(repository);
      await state.load();
      repository.deleteGate = Completer<void>();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: CollectionScreen()),
        ),
      );
      await tester.tap(find.byTooltip('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить поездку?'), findsOneWidget);
      await tester.tap(find.text('Удалить'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(repository.deleteCalls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(state.busy, isTrue);
      repository.deleteGate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Поездок нет.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );
}
