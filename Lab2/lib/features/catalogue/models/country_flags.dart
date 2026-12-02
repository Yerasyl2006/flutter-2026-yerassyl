import '../../../core/json_fields.dart';

class CountryFlags {
  const CountryFlags({required this.png, required this.svg});
  final String png, svg;
  factory CountryFlags.fromJson(Map<String, dynamic> json) => CountryFlags(
    png: JsonFields.read<String>(json, 'png', 'Country.flags'),
    svg: JsonFields.read<String>(json, 'svg', 'Country.flags'),
  );
  Map<String, Object?> toJson() => {'png': png, 'svg': svg};
  CountryFlags copyWith({String? png, String? svg}) =>
      CountryFlags(png: png ?? this.png, svg: svg ?? this.svg);
}
