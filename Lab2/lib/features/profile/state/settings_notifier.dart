import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/api/api_exception.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this.preferences) {
    dark = preferences.getBool('dark') ?? false;
    defaultFilter = preferences.getString('default_filter') ?? 'all';
    photo = preferences.getString('photo');
  }
  final SharedPreferences preferences;
  late bool dark;
  late String defaultFilter;
  String? photo;
  Future<void> setDark(bool value) async {
    await preferences.setBool('dark', value);
    dark = value;
    notifyListeners();
  }

  Future<void> setFilter(String value) async {
    await preferences.setString('default_filter', value);
    defaultFilter = value;
    notifyListeners();
  }

  Future<void> savePhoto(String path) async {
    if (kIsWeb) {
      final bytes = await XFile(path).readAsBytes();
      final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      await preferences.setString('photo', dataUrl);
      photo = dataUrl;
      notifyListeners();
      return;
    }
    try {
      final directory = await getApplicationDocumentsDirectory();
      final dest =
          '${directory.path}/profile_${DateTime.now().microsecondsSinceEpoch}.jpg';
      await File(path).copy(dest);
      final previous = photo;
      await preferences.setString('photo', dest);
      photo = dest;
      notifyListeners();
      if (previous != null &&
          previous.startsWith('${directory.path}/profile_') &&
          await File(previous).exists()) {
        await File(previous).delete();
      }
    } on FileSystemException {
      throw const ValidationException('Не удалось сохранить фотографию.');
    }
  }
}
