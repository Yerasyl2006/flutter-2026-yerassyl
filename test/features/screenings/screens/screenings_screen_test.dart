import 'package:flutter/material.dart';
import '../../../fixtures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/features/screenings/data/fake_screening_repository.dart';
import '../../../widget_support.dart';

void main() {
  testWidgets('Screenings 503 offers working Retry', (tester) async {
    await pumpCampus(
      tester,
      meetings:
          FakeScreeningRepository()..nextError = const ServerException(503),
    );
    await tester.tap(find.text('Встречи'));
    await tester.pumpAndSettle();
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(
      find.text('Запланируйте первый просмотр вместе с клубом'),
      findsOneWidget,
    );
  });
  testWidgets('Empty action opens the catalogue', (tester) async {
    await pumpCampus(tester);
    await tester.tap(find.text('Встречи'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать сериал').first);
    await tester.pumpAndSettle();
    expect(find.text('Что посмотрим?'), findsOneWidget);
  });
  testWidgets('Meetings use two natural height columns with the largest text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 3.2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = FakeScreeningRepository();
    await repository.create(meeting());
    await repository.create(
      meeting(showId: 82).copyWith(showTitle: "Game of Thrones"),
    );
    await pumpCampus(tester, meetings: repository);
    await tester.tap(find.text('Встречи'));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Under the Dome'));
    final second = tester.getTopLeft(find.text('Game of Thrones'));
    expect(second.dx, greaterThan(first.dx));
    expect(second.dy, first.dy);
    expect(tester.takeException(), isNull);
  });
}
