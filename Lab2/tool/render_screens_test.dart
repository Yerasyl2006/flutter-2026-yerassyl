import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';
import 'package:tripfolio/features/catalogue/screens/catalogue_screen.dart';
import 'package:tripfolio/features/catalogue/state/catalogue_notifier.dart';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/screens/trip_form_screen.dart';
import 'package:tripfolio/features/collection/state/trips_notifier.dart';

void main() {
  testWidgets('Render documentation screenshots', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    final font = File('C:/Windows/Fonts/arial.ttf');
    if (font.existsSync()) {
      final loader = FontLoader('Documentation');
      loader.addFont(
        Future.value(ByteData.sublistView(font.readAsBytesSync())),
      );
      await loader.load();
    }
    final catalogue = CatalogueNotifier(FakeCountryRepository());
    await catalogue.load();
    final trips = TripsNotifier(FakeTripRepository());
    final key = GlobalKey();
    Widget frame(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: catalogue),
        ChangeNotifierProvider.value(value: trips),
      ],
      child: MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Documentation',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff147D73)),
          scaffoldBackgroundColor: const Color(0xffF5F7F4),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
        home: RepaintBoundary(key: key, child: child),
      ),
    );
    Future<void> save(String name) async {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        {
          final file = File('docs/screenshots/$name.png');
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
        }
        image.dispose();
      });
    }

    await tester.pumpWidget(frame(const CatalogueScreen()));
    await tester.pumpAndSettle();
    await save('catalogue');
    await tester.pumpWidget(
      frame(TripFormScreen(country: FakeCountryRepository.countries[1])),
    );
    await tester.pumpAndSettle();
    await save('form');
    await tester.pumpWidget(const SizedBox());
    catalogue.dispose();
    trips.dispose();
  });
}
