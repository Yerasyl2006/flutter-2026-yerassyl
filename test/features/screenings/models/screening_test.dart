import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/screenings/models/screening.dart';
import '../../../fixtures.dart';

void main() {
  test('Meeting JSON round trip', () {
    final item = meeting(id: '1');
    expect(Screening.fromJson(item.toJson()).toJson(), item.toJson());
  });
  test(
    'Numeric server id is supported',
    () => expect(Screening.fromJson({...meeting().toJson(), 'id': 1}).id, '1'),
  );
  test(
    'Wrong budget identifies field',
    () => expect(
      () => Screening.fromJson({...meeting().toJson(), 'budget': 'free'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('Screening.budget'),
        ),
      ),
    ),
  );
  test(
    'Wrong date identifies field',
    () => expect(
      () => Screening.fromJson({...meeting().toJson(), 'startsAt': 'bad'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('Screening.startsAt'),
        ),
      ),
    ),
  );
  test('Integer budget becomes double and notes are nullable', () {
    final item = Screening.fromJson({
      ...meeting().toJson(),
      'budget': 12,
      'notes': null,
    });
    expect(item.budget, 12.0);
    expect(item.notes, isNull);
  });
  test('Duration and cost belong to model', () {
    expect(meeting().durationMinutes, 120);
    expect(meeting().costPerPerson, 1000);
  });
  test('Copy leaves original unchanged', () {
    final original = meeting();
    expect(original.copyWith(status: 'completed').statusLabel, 'Завершена');
    expect(original.status, 'planned');
  });
}
