import 'catalogue_result.dart';

abstract interface class CountryRepository {
  Future<CatalogueResult> search(String query);
}
