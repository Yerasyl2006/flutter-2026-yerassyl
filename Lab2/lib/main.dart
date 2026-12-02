import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/api/api_transport.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/widgets/home_screen.dart';
import 'features/catalogue/data/country_repository.dart';
import 'features/catalogue/data/fake_country_repository.dart';
import 'features/catalogue/data/http_country_repository.dart';
import 'features/catalogue/models/country.dart';
import 'features/catalogue/screens/country_detail_screen.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/collection/data/trip_repository.dart';
import 'features/collection/data/fake_trip_repository.dart';
import 'features/collection/data/http_trip_repository.dart';
import 'features/collection/models/trip.dart';
import 'features/collection/screens/trip_form_screen.dart';
import 'features/collection/state/trips_notifier.dart';
import 'features/profile/data/fake_auth_repository.dart';
import 'features/profile/screens/about_screen.dart';
import 'features/profile/screens/login_screen.dart';
import 'features/profile/state/auth_notifier.dart';
import 'features/profile/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  const secure = SecureStore(FlutterSecureStorage());
  final authRepository = FakeAuthRepository(secure);
  final signedIn = await authRepository.hasSession();
  final settings = SettingsNotifier(preferences);
  final client = createTransport();
  final CountryRepository countries =
      Env.useFakes
          ? FakeCountryRepository()
          : HttpCountryRepository(
            ApiClient(
              client,
              host: Env.catalogueHost,
              secureStore: secure,
              authenticated: false,
            ),
            CatalogueCache(),
          );
  final TripRepository trips =
      Env.useFakes
          ? FakeTripRepository(preferences: preferences)
          : HttpTripRepository(
            ApiClient(
              client,
              host: Env.host,
              allowHttp: Env.useHttp,
              secureStore: secure,
            ),
            Env.basePath,
          );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(authRepository, signedIn),
        ),
        ChangeNotifierProvider(create: (_) => settings),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(countries)..load(),
        ),
        ChangeNotifierProvider(
          create:
              (_) =>
                  TripsNotifier(trips, initialFilter: settings.defaultFilter)
                    ..load(),
        ),
      ],
      child: const TripfolioApp(),
    ),
  );
}

class TripfolioApp extends StatelessWidget {
  const TripfolioApp({super.key});
  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff147D73),
      brightness: brightness,
    ),
    scaffoldBackgroundColor:
        brightness == Brightness.light
            ? const Color(0xffF5F7F4)
            : const Color(0xff101C1B),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsNotifier>().dark;
    final signedIn = context.watch<AuthNotifier>().signedIn;
    return MaterialApp(
      title: 'SaparGo',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const HomeScreen() : const LoginScreen(),
      onGenerateRoute: (settings) {
        final args = settings.arguments;
        final Widget page = switch (settings.name) {
          Routes.detail when args is Country => CountryDetailScreen(
            country: args,
          ),
          Routes.form => TripFormScreen(
            trip: args is Trip ? args : null,
            country: args is Country ? args : null,
          ),
          Routes.about => const AboutScreen(),
          Routes.login => const LoginScreen(),
          _ => signedIn ? const HomeScreen() : const LoginScreen(),
        };
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => page,
        );
      },
    );
  }
}
