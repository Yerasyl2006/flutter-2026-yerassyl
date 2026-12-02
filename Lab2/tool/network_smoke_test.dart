import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:tripfolio/core/api/api_client.dart';
import 'package:tripfolio/core/api/api_exception.dart';
import 'package:tripfolio/features/catalogue/data/http_country_repository.dart';
import 'package:tripfolio/features/collection/data/http_trip_repository.dart';
import 'package:tripfolio/features/collection/models/trip.dart';
import '../test/core/storage/memory_secure_store.dart';
import 'verification_catalogue_cache.dart';

void main() {
  test(
    'Real public catalogue and configured CRUD round trip',
    () async {
      final client = http.Client();
      addTearDown(client.close);
      final store = MemorySecureStore()..token = 'network-verification-session';
      final countries = HttpCountryRepository(
        ApiClient(
          client,
          host: 'countries.dev',
          secureStore: store,
          authenticated: false,
        ),
        VerificationCatalogueCache(),
      );
      final catalogue = await countries.search('');
      expect(catalogue.items.length, greaterThan(200));
      expect(catalogue.items.any((e) => e.code == 'KZ'), isTrue);
      final found = await countries.search('Japan');
      expect(found.items.any((e) => e.code == 'JP'), isTrue);
      expect(found.items.first.flags.svg, startsWith('https://'));
      const host = String.fromEnvironment(
        'API_HOST',
        defaultValue: '127.0.0.1:3000',
      );
      const basePath = String.fromEnvironment('API_PATH', defaultValue: '');
      const useHttp = bool.fromEnvironment('USE_HTTP', defaultValue: false);
      final trips = HttpTripRepository(
        ApiClient(
          client,
          host: host,
          allowHttp: useHttp || host == '127.0.0.1:3000',
          secureStore: store,
        ),
        basePath,
      );
      final before = await trips.getAll();
      final created = await trips.create(
        Trip(
          id: '',
          countryCode: 'JP',
          countryName: 'Japan',
          startDate: DateTime(2027, 1, 1),
          endDate: DateTime(2027, 1, 3),
          budget: 100,
          notes: 'SaparGo network verification',
        ),
      );
      var deleted = false;
      try {
        expect(created.id, isNotEmpty);
        expect((await trips.getById(created.id)).countryCode, 'JP');
        final updated = await trips.update(
          created.copyWith(
            budget: 200,
            notes: 'Updated by verification',
            status: 'booked',
          ),
        );
        expect(updated.budget, 200);
        expect(
          (await trips.getById(created.id)).notes,
          'Updated by verification',
        );
        await trips.delete(created.id);
        deleted = true;
        await expectLater(
          trips.getById(created.id),
          throwsA(isA<NotFoundException>()),
        );
        expect((await trips.getAll()).length, before.length);
      } finally {
        if (!deleted) await trips.delete(created.id);
      }
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
