import '../../../core/json_fields.dart';
import 'country_flags.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.region,
    required this.capital,
    required this.population,
    required this.flags,
    this.languages = const [],
    this.currency,
  });
  final String code, name, region;
  final String? capital, currency;
  final int population;
  final CountryFlags flags;
  final List<String> languages;
  String get emoji =>
      String.fromCharCodes(code.toUpperCase().codeUnits.map((c) => c + 127397));
  Uri get mapUrl =>
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': name});
  factory Country.fromJson(Map<String, dynamic> j) {
    final rawLanguages =
        JsonFields.read<List?>(j, 'languages', 'Country') ?? const [];
    final languages = <String>[];
    for (var i = 0; i < rawLanguages.length; i++) {
      final path = 'Country.languages[$i]';
      languages.add(
        JsonFields.read<String>(
          JsonFields.object(rawLanguages[i], path),
          'name',
          path,
        ),
      );
    }
    var currency = JsonFields.read<String?>(j, 'currency', 'Country');
    if (currency == null) {
      final currencies = JsonFields.read<List?>(j, 'currencies', 'Country');
      if (currencies != null && currencies.isNotEmpty) {
        currency = JsonFields.read<String?>(
          JsonFields.object(currencies.first, 'Country.currencies[0]'),
          'code',
          'Country.currencies[0]',
        );
      }
    }
    return Country(
      code: JsonFields.read<String>(j, 'alpha2Code', 'Country'),
      name: JsonFields.read<String>(j, 'name', 'Country'),
      region: JsonFields.read<String>(j, 'region', 'Country'),
      capital: JsonFields.read<String?>(j, 'capital', 'Country'),
      population: JsonFields.read<num>(j, 'population', 'Country').toInt(),
      flags: CountryFlags.fromJson(
        JsonFields.read<Map<String, dynamic>>(j, 'flags', 'Country'),
      ),
      languages: List.unmodifiable(languages),
      currency: currency,
    );
  }
  Map<String, Object?> toJson() => {
    'alpha2Code': code,
    'name': name,
    'region': region,
    'capital': capital,
    'population': population,
    'flags': flags.toJson(),
    'languages': languages.map((e) => {'name': e}).toList(),
    'currency': currency,
  };
  Country copyWith({
    String? code,
    String? name,
    String? region,
    String? capital,
    int? population,
    CountryFlags? flags,
    List<String>? languages,
    String? currency,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    region: region ?? this.region,
    capital: capital ?? this.capital,
    population: population ?? this.population,
    flags: flags ?? this.flags,
    languages:
        languages == null ? this.languages : List.unmodifiable(languages),
    currency: currency ?? this.currency,
  );
}
