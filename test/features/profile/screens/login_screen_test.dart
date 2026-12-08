import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_screen/core/api/api_client.dart';
import 'package:campus_screen/core/api/api_exception.dart';
import 'package:campus_screen/core/routes.dart';
import 'package:campus_screen/features/profile/screens/login_screen.dart';
import '../../../core/storage/test_store.dart';
import '../../../widget_support.dart';
import '../../../fixtures.dart';

void main() {
  testWidgets('Auth gate resets all routes after API 401', (tester) async {
    final state = await pumpCampus(tester, signedIn: false);
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('email')),
      'student@example.com',
    );
    await tester.enterText(find.byKey(const Key('password')), 'screen123');
    await tester.ensureVisible(find.text('Войти в клуб'));
    await tester.tap(find.text('Войти в клуб'));
    await tester.pumpAndSettle();
    expect(find.text('Что посмотрим?'), findsOneWidget);
    final context = tester.element(find.text('Что посмотрим?'));
    unawaited(Navigator.pushNamed(context, Routes.show, arguments: sampleShow));
    await tester.pumpAndSettle();
    expect(find.text('О сериале'), findsOneWidget);
    final api = ApiClient(
      MockClient((_) async => http.Response('{}', 401)),
      host: 'crud.example',
      secureStore: TestStore(),
      onUnauthorized: state.auth.expire,
    );
    await expectLater(
      api.send('GET', '/screenings'),
      throwsA(isA<UnauthorizedException>()),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('О сериале'), findsNothing);
  });
  testWidgets('Invalid credentials show field errors', (tester) async {
    await pumpCampus(tester, signedIn: false);
    await tester.enterText(find.byKey(const Key('email')), 'wrong');
    await tester.enterText(find.byKey(const Key('password')), '1');
    await tester.ensureVisible(find.text('Войти в клуб'));
    await tester.tap(find.text('Войти в клуб'));
    await tester.pumpAndSettle();
    expect(find.text('Укажите корректную почту'), findsOneWidget);
    expect(find.text('Минимум 6 символов'), findsOneWidget);
  });
}
