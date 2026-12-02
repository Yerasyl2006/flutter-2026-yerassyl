import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/features/collection/models/trip.dart';

void main() {
  final trip = Trip(
    id: '',
    countryCode: 'KZ',
    countryName: 'Kazakhstan',
    startDate: DateTime(2027, 1, 1),
    endDate: DateTime(2027, 1, 3),
    budget: 50000,
  );
  test(
    'Trip round trips all fields',
    () => expect(Trip.fromJson(trip.toJson()).toJson(), trip.toJson()),
  );
  test('Trip accepts integer budget as double', () {
    final json = trip.toJson()..['budget'] = 100;
    expect(Trip.fromJson(json).budget, 100.0);
  });
  test('Trip rejects invalid date', () {
    final json = trip.toJson()..['startDate'] = 'invalid';
    expect(() => Trip.fromJson(json), throwsFormatException);
  });
  test('Trip rejects wrong budget type', () {
    final json = trip.toJson()..['budget'] = 'one';
    expect(() => Trip.fromJson(json), throwsFormatException);
  });
  test('Trip duration includes both dates', () => expect(trip.durationDays, 3));
  test('Trip accepts numeric json-server identifiers', () {
    final trip = Trip.fromJson({
      'id': 1,
      'countryCode': 'JP',
      'countryName': 'Japan',
      'startDate': '2027-01-01',
      'endDate': '2027-01-02',
      'budget': 10,
    });
    expect(trip.id, '1');
  });
}
