import '../../../core/api/api_exception.dart';
import '../models/country.dart';
import '../models/country_flags.dart';
import 'catalogue_result.dart';
import 'country_repository.dart';

class FakeCountryRepository implements CountryRepository {
  ApiException? nextError;
  static const countries = [
    Country(
      code: 'KZ',
      name: 'Kazakhstan',
      region: 'Asia',
      capital: 'Astana',
      population: 20000000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['Kazakh', 'Russian'],
      currency: 'KZT',
    ),
    Country(
      code: 'JP',
      name: 'Japan',
      region: 'Asia',
      capital: 'Tokyo',
      population: 124000000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['Japanese'],
      currency: 'JPY',
    ),
    Country(
      code: 'IT',
      name: 'Italy',
      region: 'Europe',
      capital: 'Rome',
      population: 59000000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['Italian'],
      currency: 'EUR',
    ),
    Country(
      code: 'IS',
      name: 'Iceland',
      region: 'Europe',
      capital: 'Reykjavik',
      population: 393000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['Icelandic'],
      currency: 'ISK',
    ),
    Country(
      code: 'TR',
      name: 'Turkey',
      region: 'Asia',
      capital: 'Ankara',
      population: 85000000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['Turkish'],
      currency: 'TRY',
    ),
    Country(
      code: 'FR',
      name: 'France',
      region: 'Europe',
      capital: 'Paris',
      population: 68000000,
      flags: CountryFlags(png: '', svg: ''),
      languages: ['French'],
      currency: 'EUR',
    ),
  ];
  @override
  Future<CatalogueResult> search(String query) async {
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
    return CatalogueResult(
      countries
          .where((e) => e.name.toLowerCase().contains(query.toLowerCase()))
          .toList(),
    );
  }
}
