import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/screenings/screens/screening_form_screen.dart';
import '../../../widget_support.dart';
import '../../../fixtures.dart';

void main() {
  testWidgets('Venue, seats and budget validate beside fields', (tester) async {
    await pumpCampus(tester, screen: ScreeningFormScreen(show: sampleShow));
    await tester.enterText(find.byKey(const Key('seats')), '0');
    await tester.enterText(find.byKey(const Key('budget')), '-5');
    await tester.ensureVisible(find.text('Сохранить встречу'));
    await tester.tap(find.text('Сохранить встречу'));
    await tester.pumpAndSettle();
    expect(find.text('Укажите место встречи'), findsOneWidget);
    expect(find.text('От 1 до 100 участников'), findsOneWidget);
    expect(find.text('Укажите неотрицательный бюджет'), findsOneWidget);
  });
  testWidgets('End before start is rejected', (tester) async {
    await pumpCampus(
      tester,
      screen: ScreeningFormScreen(
        screening: meeting(
          id: '1',
          start: DateTime(2027, 1, 10, 20),
          end: DateTime(2027, 1, 10, 18),
        ),
      ),
    );
    await tester.ensureVisible(find.text('Сохранить встречу'));
    await tester.tap(find.text('Сохранить встречу'));
    await tester.pumpAndSettle();
    expect(find.text('Окончание должно быть позже начала'), findsOneWidget);
  });
  testWidgets('Venue survives keyboard dismissal', (tester) async {
    await pumpCampus(tester, screen: ScreeningFormScreen(show: sampleShow));
    await tester.enterText(find.byKey(const Key('venue')), 'Library hall');
    tester.testTextInput.hide();
    await tester.pump();
    expect(find.text('Library hall'), findsOneWidget);
  });
}
