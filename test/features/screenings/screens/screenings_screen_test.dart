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
}
