import 'package:flutter_test/flutter_test.dart';
import 'package:campus_screen/features/profile/models/club_profile.dart';

void main() {
  test('Profile round trips', () {
    const item = ClubProfile(name: 'Club', dark: true, filter: 'planned');
    expect(ClubProfile.fromJson(item.toJson()).toJson(), item.toJson());
  });
  test(
    'Profile reports bad field',
    () => expect(
      () => ClubProfile.fromJson({
        'name': 'Club',
        'dark': 'yes',
        'filter': 'all',
        'photo': null,
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('ClubProfile.dark'),
        ),
      ),
    ),
  );
}
