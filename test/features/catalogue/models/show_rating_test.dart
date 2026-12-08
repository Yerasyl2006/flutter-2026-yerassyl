import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/catalogue/models/show_rating.dart';

void main() {
  test(
    'Rating round trips null',
    () => expect(
      ShowRating.fromJson(const ShowRating(null).toJson()).average,
      isNull,
    ),
  );
  test(
    'Rating accepts integers',
    () => expect(ShowRating.fromJson({'average': 7}).average, 7.0),
  );
  test(
    'Rating rejects strings',
    () => expect(
      () => ShowRating.fromJson({'average': 'bad'}),
      throwsFormatException,
    ),
  );
}
