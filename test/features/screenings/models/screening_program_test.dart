import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/screenings/models/screening_program.dart';
import '../../../fixtures.dart';

void main() {
  test('Join composes both resources', () {
    final joined = ScreeningProgram.join(meeting(), sampleShow);
    expect(joined.show.rating.average, 6.6);
    expect(joined.screening.venue, 'Campus Hall');
    expect(joined.heading, contains(sampleShow.name));
  });
  test(
    'Join rejects mismatched identifiers',
    () => expect(
      () => ScreeningProgram.join(meeting(showId: 999), sampleShow),
      throwsA(isA<BadResponseException>()),
    ),
  );
}
