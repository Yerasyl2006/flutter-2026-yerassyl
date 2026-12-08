import '../models/club_profile.dart';

abstract interface class ProfileRepository {
  Future<ClubProfile> load();
  Future<void> save(ClubProfile value);
}
