import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/catalogue/data/fake_show_repository.dart';
import '../../../widget_support.dart';

void main() {
  testWidgets('Catalogue 503 shows status and Retry restores data', (
    tester,
  ) async {
    await pumpCampus(
      tester,
      shows: FakeShowRepository()..nextError = const ServerException(503),
    );
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Under the Dome'), findsOneWidget);
  });
  testWidgets('Catalogue switches to grid at 600 pixels', (tester) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpCampus(tester);
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Catalogue supports largest text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpCampus(tester);
    expect(find.text('Что посмотрим?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
