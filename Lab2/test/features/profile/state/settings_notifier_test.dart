import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tripfolio/features/profile/state/settings_notifier.dart';

void main() {
  test('Settings survive notifier recreation', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsNotifier(prefs);
    await settings.setDark(true);
    await settings.setFilter('visited');
    final restored = SettingsNotifier(prefs);
    expect(restored.dark, isTrue);
    expect(restored.defaultFilter, 'visited');
    settings.dispose();
    restored.dispose();
  });
}
