import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/catalogue/models/show_item.dart';
import '../../../fixtures.dart';

void main() {
  test('OMDb detail maps nested rating, numeric strings, and round trips', () {
    final value = ShowItem.fromOmdb(omdbMovie);
    expect(value.id, 3896198);
    expect(value.runtime, 136);
    expect(value.rating.average, 7.6);
    expect(value.genres, ['Action', 'Adventure']);
    expect(value.premiered?.year, 2017);
    expect(ShowItem.fromJson(value.toJson()).toJson(), value.toJson());
  });
  test('OMDb N/A and search summaries keep optional fields nullable', () {
    final value = ShowItem.fromOmdb({
      'Title': 'Test',
      'imdbID': 'tt0000001',
      'Poster': 'N/A',
      'Runtime': 'N/A',
      'Year': 'N/A',
    });
    expect(value.image, isNull);
    expect(value.runtime, isNull);
    expect(value.premiered, isNull);
    expect(value.rating.average, isNull);
    expect(value.genres, isEmpty);
  });
  test('OMDb invalid IMDb id identifies its field', () {
    expect(
      () => ShowItem.fromOmdb({...omdbMovie, 'imdbID': 'bad'}),
      throwsFormatException,
    );
  });
  test('OMDb invalid nested rating identifies its field', () {
    expect(
      () => ShowItem.fromOmdb({
        ...omdbMovie,
        'Ratings': [
          {'Source': 'Internet Movie Database', 'Value': 4},
        ],
      }),
      throwsFormatException,
    );
  });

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
