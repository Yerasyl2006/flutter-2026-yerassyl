import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/parse_response.dart';
import '../models/club_profile.dart';
import 'profile_repository.dart';

class PreferencesProfileRepository implements ProfileRepository {
  PreferencesProfileRepository(this.preferences);
  final SharedPreferences preferences;
  @override
  Future<ClubProfile> load() async {
    final raw = preferences.getString('club_profile');
    return raw == null
        ? const ClubProfile()
        : parseResponse(
          'ClubProfile',
          () => ClubProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
  }

  @override
  Future<void> save(ClubProfile value) async {
    if (!await preferences.setString(
      'club_profile',
      jsonEncode(value.toJson()),
    )) {
      throw const ValidationException('Не удалось сохранить настройки.');
    }
  }
}
