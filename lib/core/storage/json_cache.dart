import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JsonCache {
  Future<File> _file() async =>
      File('${(await getApplicationDocumentsDirectory()).path}/shows.json');
  Future<void> write(String query, List<Map<String, dynamic>> items) async {
    final text = jsonEncode({
      'query': query,
      'savedAt': DateTime.now().toIso8601String(),
      'items': items,
    });
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).setString(
        'show_cache',
        text,
      );
      return;
    }
    final file = await _file();
    final temp = File('${file.path}.writing');
    await temp.writeAsString(text, flush: true);
    await temp.rename(file.path);
  }

  Future<Map<String, dynamic>?> read([String? query]) async {
    try {
      final String? raw;
      if (kIsWeb) {
        raw = (await SharedPreferences.getInstance()).getString('show_cache');
      } else {
        final file = await _file();
        raw = await file.exists() ? await file.readAsString() : null;
      }
      if (raw == null) return null;
      final value = jsonDecode(raw) as Map<String, dynamic>;
      return query == null || value['query'] == query ? value : null;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
