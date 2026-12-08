import 'package:campus_screen/core/storage/json_cache.dart';

class MemoryCache extends JsonCache {
  Map<String, dynamic>? value;
  @override
  Future<void> write(String query, List<Map<String, dynamic>> items) async {
    value = {
      'query': query,
      'items': items,
      'savedAt': '2026-12-08T12:00:00.000',
    };
  }

  @override
  Future<Map<String, dynamic>?> read([String? query]) async =>
      query == null || query == value?['query'] ? value : null;
}
