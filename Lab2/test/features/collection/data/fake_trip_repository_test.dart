import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/models/trip.dart';

void main() {
  test('Fake trips survive repository recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = FakeTripRepository(preferences: prefs);
    await repository.create(
      Trip(
        id: '',
        countryCode: 'KZ',
        countryName: 'Kazakhstan',
        startDate: DateTime(2027),
        endDate: DateTime(2027),
        budget: 100,
      ),
    );
    expect((await FakeTripRepository(preferences: prefs).getAll()).length, 1);
  });
}
