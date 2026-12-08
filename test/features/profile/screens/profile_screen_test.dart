import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../widget_support.dart';

void main() {
  testWidgets('Profile saves club name and dark theme', (tester) async {
    final state = await pumpCampus(tester);
    await tester.tap(find.text('Мой клуб'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('club-name')), 'Campus Club');
    await tester.ensureVisible(find.text('Сохранить название'));
    await tester.tap(find.text('Сохранить название'));
    await tester.pumpAndSettle();
    expect(state.profile.profile.name, 'Campus Club');
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(state.profile.profile.dark, isTrue);
  });
}
