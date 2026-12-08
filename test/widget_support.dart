import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:campus_screen/main.dart';
import 'package:campus_screen/features/catalogue/data/fake_show_repository.dart';
import 'package:campus_screen/features/catalogue/state/catalogue_notifier.dart';
import 'package:campus_screen/features/screenings/data/fake_screening_repository.dart';
import 'package:campus_screen/features/screenings/state/screenings_notifier.dart';
import 'package:campus_screen/features/profile/data/fake_session_repository.dart';
import 'package:campus_screen/features/profile/data/fake_profile_repository.dart';
import 'package:campus_screen/features/profile/state/auth_notifier.dart';
import 'package:campus_screen/features/profile/state/profile_notifier.dart';
import 'core/storage/test_store.dart';

Future<
  ({
    AuthNotifier auth,
    CatalogueNotifier catalogue,
    ScreeningsNotifier screenings,
    ProfileNotifier profile,
  })
>
pumpCampus(
  WidgetTester tester, {
  bool signedIn = true,
  FakeShowRepository? shows,
  FakeScreeningRepository? meetings,
  Widget? screen,
  GlobalKey? captureKey,
}) async {
  final auth = AuthNotifier(
    FakeSessionRepository(TestStore()),
    signedIn: signedIn,
  );
  final repository = shows ?? FakeShowRepository();
  final catalogue = CatalogueNotifier(repository);
  await catalogue.load();
  final screenings = ScreeningsNotifier(
    meetings ?? FakeScreeningRepository(),
    repository,
  );
  await screenings.load();
  final profile = ProfileNotifier(FakeProfileRepository());
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: catalogue),
        ChangeNotifierProvider.value(value: screenings),
        ChangeNotifierProvider.value(value: profile),
      ],
      child: RepaintBoundary(
        key: captureKey,
        child:
            screen == null
                ? const CampusScreenApp()
                : MaterialApp(
                  locale: const Locale('ru'),
                  supportedLocales: const [Locale('ru')],
                  localizationsDelegates: GlobalMaterialLocalizations.delegates,
                  home: screen,
                ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(auth.dispose);
  addTearDown(catalogue.dispose);
  addTearDown(screenings.dispose);
  addTearDown(profile.dispose);
  return (
    auth: auth,
    catalogue: catalogue,
    screenings: screenings,
    profile: profile,
  );
}
