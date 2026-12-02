import 'package:tripfolio/features/catalogue/data/catalogue_result.dart';
import 'package:tripfolio/features/catalogue/data/country_repository.dart';

class ControlledCountryRepository implements CountryRepository {
  final List<Future<CatalogueResult> Function(String)> responses = [];
  int calls = 0;
  @override
  Future<CatalogueResult> search(String query) => responses[calls++](query);
}
