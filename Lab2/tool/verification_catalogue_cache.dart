import 'package:tripfolio/core/storage/catalogue_cache.dart';

class VerificationCatalogueCache extends CatalogueCache {
  Map<String, dynamic>? value;
  @override
  Future<void> save(List<Map<String, Object?>> items, String query) async {
    value = {
      'items': items,
      'query': query,
      'savedAt': DateTime.now().toIso8601String(),
    };
  }

  @override
  Future<Map<String, dynamic>?> read(String query) async =>
      value?['query'] == query ? value : null;
}
