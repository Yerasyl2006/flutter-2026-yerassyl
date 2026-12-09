import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/api/transport.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/json_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/widgets/home_shell.dart';
import 'features/catalogue/data/show_repository.dart';
import 'features/catalogue/data/fake_show_repository.dart';
import 'features/catalogue/data/http_show_repository.dart';
import 'features/catalogue/data/omdb_show_repository.dart';
import 'features/catalogue/models/show_item.dart';
import 'features/catalogue/screens/show_detail_loader.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/screenings/data/screening_repository.dart';
import 'features/screenings/data/fake_screening_repository.dart';
import 'features/screenings/data/http_screening_repository.dart';
import 'features/screenings/models/screening.dart';
import 'features/screenings/screens/screening_form_screen.dart';
import 'features/screenings/screens/screening_detail_screen.dart';
import 'features/screenings/state/screenings_notifier.dart';
import 'features/profile/data/fake_session_repository.dart';
import 'features/profile/data/preferences_profile_repository.dart';
import 'features/profile/models/club_profile.dart';
import 'features/profile/screens/login_screen.dart';
import 'features/profile/screens/about_screen.dart';
import 'features/profile/state/auth_notifier.dart';
import 'features/profile/state/profile_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  const secure = SecureStore(FlutterSecureStorage());
  final sessions = FakeSessionRepository(secure);
  final auth = AuthNotifier(sessions, signedIn: await sessions.hasSession());
  final profileRepository = PreferencesProfileRepository(prefs);
  ClubProfile profile;
  ApiException? profileError;
  try {
    profile = await profileRepository.load();
  } on ApiException catch (error) {
    profile = const ClubProfile();
    profileError = error;
  }
  final client = createTransport();
  final ShowRepository shows =
      Env.fakes
          ? FakeShowRepository()
          : Env.catalogue == 'www.omdbapi.com'
          ? OmdbShowRepository(
            ApiClient(
              client,
              host: Env.catalogue,
              secureStore: secure,
              authenticated: false,
            ),
            JsonCache(),
            apiKey: Env.omdbKey,
          )
          : HttpShowRepository(
            ApiClient(
              client,
              host: Env.catalogue,
              secureStore: secure,
              authenticated: false,
            ),
            JsonCache(),
          );
  final ScreeningRepository screenings =
      Env.fakes
          ? FakeScreeningRepository(preferences: prefs)
          : HttpScreeningRepository(
            ApiClient(
              client,
              host: Env.host,
              secureStore: secure,
              allowHttp: Env.http,
              onUnauthorized: auth.expire,
            ),
            Env.path,
          );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => auth),
        ChangeNotifierProvider(
          create:
              (_) => ProfileNotifier(
                profileRepository,
                profile: profile,
                initialError: profileError,
              ),
        ),
        ChangeNotifierProvider(create: (_) => CatalogueNotifier(shows)..load()),
        ChangeNotifierProvider(
          create:
              (_) =>
                  ScreeningsNotifier(screenings, shows, filter: profile.filter)
                    ..load(),
        ),
      ],
      child: const CampusScreenApp(),
    ),
  );
}

class CampusScreenApp extends StatelessWidget {
  const CampusScreenApp({super.key});
  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff4856C8),
      brightness: brightness,
    ),
    scaffoldBackgroundColor:
        brightness == Brightness.light
            ? const Color(0xffF4F6FF)
            : const Color(0xff111525),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor:
          brightness == Brightness.light
              ? Colors.white
              : const Color(0xff1C2235),
      indicatorColor:
          brightness == Brightness.light
              ? const Color(0xffE7E9FC)
              : const Color(0xff3A416B),
      elevation: 0,
      height: 72,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    cardTheme: CardTheme(
      color:
          brightness == Brightness.light
              ? Colors.white
              : const Color(0xff1C2235),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor:
          brightness == Brightness.light
              ? Colors.white
              : const Color(0xff1C2235),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 72,
      backgroundColor:
          brightness == Brightness.light
              ? const Color(0xffF4F6FF)
              : const Color(0xff111525),
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: -.6,
        color:
            brightness == Brightness.light
                ? const Color(0xff20263F)
                : const Color(0xffE9EBF9),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final dark = context.watch<ProfileNotifier>().profile.dark;
    return MaterialApp(
      key: ValueKey(auth.signedIn),
      title: 'CampusScreen',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: auth.signedIn ? const HomeShell() : const LoginScreen(),
      onGenerateRoute: (settings) {
        final args = settings.arguments;
        final Widget page = switch (settings.name) {
          Routes.show when args is ShowItem => ShowDetailLoader(
            id: args.id,
            load: context.read<CatalogueNotifier>().details,
          ),
          Routes.form when args is ShowItem => ScreeningFormScreen(show: args),
          Routes.form when args is Screening => ScreeningFormScreen(
            screening: args,
          ),
          Routes.screening when args is String => ScreeningDetailScreen(
            id: args,
            load: context.read<ScreeningsNotifier>().program,
          ),
          Routes.about => const AboutScreen(),
          _ => auth.signedIn ? const HomeShell() : const LoginScreen(),
        };
        return MaterialPageRoute<Object?>(
          settings: settings,
          builder: (_) => page,
        );
      },
    );
  }
}
