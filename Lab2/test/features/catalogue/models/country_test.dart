import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/features/catalogue/models/country.dart';
import 'package:tripfolio/features/catalogue/data/fake_country_repository.dart';

void main() {
  test('Country round trips nested flags and languages', () {
    final country = FakeCountryRepository.countries.first;
    final restored = Country.fromJson(country.toJson());
    expect(restored.toJson(), country.toJson());
    expect(restored.emoji, '🇰🇿');
  });
  test('Country rejects wrong population type', () {
    final json =
        FakeCountryRepository.countries.first.toJson()..['population'] = 'many';
    expect(() => Country.fromJson(json), throwsFormatException);
  });
  test('Country accepts missing optional fields', () {
    final json =
        FakeCountryRepository.countries.first.toJson()
          ..['capital'] = null
          ..['currency'] = null
          ..['languages'] = null;
    final country = Country.fromJson(json);
    expect(country.capital, isNull);
    expect(country.languages, isEmpty);
  });
}
