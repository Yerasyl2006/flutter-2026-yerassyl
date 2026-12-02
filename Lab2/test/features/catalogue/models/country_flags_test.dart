import 'package:flutter_test/flutter_test.dart';
import 'package:tripfolio/features/catalogue/models/country_flags.dart';

void main() {
  test('Flags round trip', () {
    const flags = CountryFlags(
      png: 'https://example.org/kz.png',
      svg: 'https://example.org/kz.svg',
    );
    expect(CountryFlags.fromJson(flags.toJson()).toJson(), flags.toJson());
  });
  test('Flags reject wrong field type', () {
    expect(
      () => CountryFlags.fromJson({'png': 1, 'svg': ''}),
      throwsFormatException,
    );
  });
}
