import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CatalogueCache {
  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/countries.json');
  Future<void> save(List<Map<String, Object?>> items, String query) async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        'catalogue_cache_web',
        jsonEncode({
          'savedAt': DateTime.now().toIso8601String(),
          'query': query,
          'items': items,
        }),
      );
      return;
    }
    final file = await _file();
    final temp = File('${file.path}.writing');
    await temp.writeAsString(
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'query': query,
        'items': items,
      }),
      flush: true,
    );
    await temp.rename(file.path);
  }

  Future<Map<String, dynamic>?> read(String query) async {
    try {
      if (kIsWeb) {
        final preferences = await SharedPreferences.getInstance();
        final raw = preferences.getString('catalogue_cache_web');
        if (raw == null) return null;
        final data = jsonDecode(raw) as Map<String, dynamic>;
        return data['query'] == query ? data : null;
      }
      final file = await _file();
      if (!await file.exists()) return null;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return data['query'] == query ? data : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
