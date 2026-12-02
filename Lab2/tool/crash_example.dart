import 'package:tripfolio/features/collection/models/trip.dart';

void main() {
  Trip.fromJson({
    'id': '1',
    'countryCode': 'JP',
    'countryName': 'Japan',
    'startDate': 'broken',
    'endDate': '2027-01-02',
    'budget': 1,
  });
}
