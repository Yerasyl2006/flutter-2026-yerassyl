import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tripfolio/features/profile/data/fake_auth_repository.dart';
import 'package:tripfolio/features/profile/screens/login_screen.dart';
import 'package:tripfolio/features/profile/state/auth_notifier.dart';
import '../../../core/storage/memory_secure_store.dart';

void main() {
  testWidgets(
    'Invalid email and short password show field errors without a session',
    (tester) async {
      final store = MemorySecureStore();
      final state = AuthNotifier(FakeAuthRepository(store), false);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.enterText(find.byType(TextFormField).at(0), 'invalid');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.ensureVisible(find.text('Начать путешествие'));
      await tester.tap(find.text('Начать путешествие'));
      await tester.pumpAndSettle();
      expect(find.text('Введите корректную почту'), findsOneWidget);
      expect(find.text('Не менее 6 символов'), findsOneWidget);
      expect(store.token, isNull);
      await tester.pumpWidget(const SizedBox());
      state.dispose();
    },
  );
}
