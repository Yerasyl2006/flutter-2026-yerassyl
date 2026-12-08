import '../../../core/api/api_exception.dart';
import '../models/club_profile.dart';
import 'profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  ClubProfile value = const ClubProfile();
  ApiException? nextError;
  void _check() {
    final failure = nextError;
    nextError = null;
    if (failure != null) throw failure;
  }

  @override
  Future<ClubProfile> load() async {
    _check();
    return value;
  }

  @override
  Future<void> save(ClubProfile value) async {
    _check();
    this.value = value;
  }
}
