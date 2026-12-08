import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/catalogue/models/show_item.dart';
import '../../../fixtures.dart';

void main() {
  test(
    'Show JSON round trip',
    () => expect(
      ShowItem.fromJson(sampleShow.toJson()).toJson(),
      sampleShow.toJson(),
    ),
  );
  test(
    'Bad name identifies field',
    () => expect(
      () => ShowItem.fromJson({...sampleShow.toJson(), 'name': 2}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('Show.name'),
        ),
      ),
    ),
  );
  test('Nullable image and runtime', () {
    final show = ShowItem.fromJson({
      ...sampleShow.toJson(),
      'image': null,
      'runtime': null,
    });
    expect(show.image, isNull);
    expect(show.runtime, isNull);
  });
  test(
    'Nested bad rating identifies field',
    () => expect(
      () => ShowItem.fromJson({
        ...sampleShow.toJson(),
        'rating': {'average': 'bad'},
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('Show.rating.average'),
        ),
      ),
    ),
  );
  test(
    'Invalid date identifies field',
    () => expect(
      () => ShowItem.fromJson({...sampleShow.toJson(), 'premiered': 'bad'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('Show.premiered'),
        ),
      ),
    ),
  );
  test(
    'Summary strips markup',
    () => expect(
      sampleShow.copyWith(summary: '<p>A &amp; B</p>').plainSummary,
      'A & B',
    ),
  );
}
