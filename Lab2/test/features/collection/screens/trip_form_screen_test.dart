import 'package:tripfolio/features/collection/models/trip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/screens/trip_form_screen.dart';
import 'package:tripfolio/features/collection/state/trips_notifier.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    TripsNotifier state, {
    Trip? trip,
  }) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: const [Locale('ru')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Builder(
            builder:
                (context) => Scaffold(
                  body: TextButton(
                    onPressed:
                        () => Navigator.push<void>(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => TripFormScreen(
                                  trip: trip,
                                  country: FakeCountryRepository.countries[1],
                                ),
                          ),
                        ),
                    child: const Text('Open'),
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('Dirty form asks before leaving', (tester) async {
    final state = TripsNotifier(FakeTripRepository());
    await open(tester, state);
    await tester.enterText(find.byType(TextFormField).first, 'Italy');
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Не сохранять изменения?'), findsOneWidget);
    await tester.tap(find.text('Выйти'));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets('Form rejects negative budget beside the field', (tester) async {
    final state = TripsNotifier(FakeTripRepository());
    await open(tester, state);
    await tester.enterText(find.byType(TextFormField).at(3), '-10');
    await tester.pumpAndSettle();
    expect(find.text('Введите неотрицательную сумму'), findsOneWidget);
    expect(state.count, 0);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('A clean form leaves without a discard dialog', (tester) async {
    final state = TripsNotifier(FakeTripRepository());
    await open(tester, state);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Не сохранять изменения?'), findsNothing);
    expect(find.text('Open'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets('End date before start date is rejected at the field', (
    tester,
  ) async {
    final state = TripsNotifier(FakeTripRepository());
    final trip = Trip(
      id: '',
      countryCode: 'JP',
      countryName: 'Japan',
      startDate: DateTime(2027, 1, 3),
      endDate: DateTime(2027, 1, 1),
      budget: 100,
    );
    await open(tester, state, trip: trip);
    await tester.ensureVisible(find.text('Сохранить поездку'));
    await tester.tap(find.text('Сохранить поездку'));
    await tester.pumpAndSettle();
    expect(find.text('Окончание не может быть раньше начала'), findsOneWidget);
    expect(state.count, 0);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
  testWidgets(
    'Saving a dirty valid form returns the item without asking to discard',
    (tester) async {
      final state = TripsNotifier(FakeTripRepository());
      final trip = Trip(
        id: '',
        countryCode: 'JP',
        countryName: 'Japan',
        startDate: DateTime(2027, 1, 1),
        endDate: DateTime(2027, 1, 3),
        budget: 100,
      );
      await open(tester, state, trip: trip);
      await tester.enterText(find.byType(TextFormField).at(4), 'Tokyo');
      await tester.ensureVisible(find.text('Сохранить поездку'));
      await tester.tap(find.text('Сохранить поездку'));
      await tester.pumpAndSettle();
      expect(find.text('Не сохранять изменения?'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
      expect(state.items.single.notes, 'Tokyo');
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );
}
