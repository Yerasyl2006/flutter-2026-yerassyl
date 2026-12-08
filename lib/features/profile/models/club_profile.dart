import '../../../core/json_fields.dart';

class ClubProfile {
  const ClubProfile({
    this.name = 'Мой киноклуб',
    this.dark = false,
    this.filter = 'all',
    this.photo,
  });
  final String name, filter;
  final bool dark;
  final String? photo;
  factory ClubProfile.fromJson(Map<String, dynamic> j) => ClubProfile(
    name: JsonFields.read<String>(j, 'name', 'ClubProfile'),
    dark: JsonFields.read<bool>(j, 'dark', 'ClubProfile'),
    filter: JsonFields.read<String>(j, 'filter', 'ClubProfile'),
    photo: JsonFields.read<String?>(j, 'photo', 'ClubProfile'),
  );
  Map<String, dynamic> toJson() => {
    'name': name,
    'dark': dark,
    'filter': filter,
    'photo': photo,
  };
  ClubProfile copyWith({
    String? name,
    bool? dark,
    String? filter,
    String? photo,
  }) => ClubProfile(
    name: name ?? this.name,
    dark: dark ?? this.dark,
    filter: filter ?? this.filter,
    photo: photo ?? this.photo,
  );
}
