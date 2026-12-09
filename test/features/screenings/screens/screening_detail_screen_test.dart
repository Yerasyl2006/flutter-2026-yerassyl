import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/screenings/data/fake_screening_repository.dart';
import '../../../widget_support.dart';
import '../../../fixtures.dart';

void main() {
  testWidgets('Editing a meeting reloads its program without async setState', (
    tester,
  ) async {
    final repository = FakeScreeningRepository();
    await repository.create(meeting());
    await pumpCampus(tester, meetings: repository);
    await tester.tap(find.text('Встречи'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Программа встречи'));
    await tester.tap(find.text('Программа встречи'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Изменить встречу'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Изменить встречу'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('budget')), '9000');
    tester.testTextInput.hide();
    await tester.ensureVisible(find.text('Сохранить встречу'));
    await tester.tap(find.text('Сохранить встречу'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Бюджет: 9000 ₸'), findsOneWidget);
  });
}
