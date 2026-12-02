import '../models/country.dart';

class CatalogueResult {
  const CatalogueResult(this.items, {this.stale = false, this.savedAt});
  final List<Country> items;
  final bool stale;
  final DateTime? savedAt;
}
