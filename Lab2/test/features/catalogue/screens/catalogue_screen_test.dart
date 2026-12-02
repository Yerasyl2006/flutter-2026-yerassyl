import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';
import 'package:tripfolio/features/catalogue/screens/catalogue_screen.dart';
import 'package:tripfolio/features/catalogue/state/catalogue_notifier.dart';

void main() {
  testWidgets('Catalogue error shows status and Retry recovers', (
    tester,
  ) async {
    final fake =
        FakeCountryRepository()..nextError = const ServerException(503);
    final state = CatalogueNotifier(fake);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CatalogueScreen()),
      ),
    );
    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
