import 'dart:io';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/catalogue_cache.dart';
import '../models/country.dart';
import 'catalogue_result.dart';
import 'country_repository.dart';

class HttpCountryRepository implements CountryRepository {
  HttpCountryRepository(this.api, this.cache);
  final ApiClient api;
  final CatalogueCache cache;
  List<Country> _parse(Object? raw) {
    try {
      return List.unmodifiable(
        (raw as List).map((e) => Country.fromJson(e as Map<String, dynamic>)),
      );
    } on TypeError catch (e) {
      throw BadResponseException('Country: неверный тип поля: $e');
    } on FormatException catch (e) {
      throw BadResponseException('Country: неверное поле: $e');
    }
  }

  @override
  Future<CatalogueResult> search(String query) async {
    try {
      final path =
          query.trim().isEmpty ? '/countries' : '/name/${query.trim()}';
      final items = _parse(await api.send('GET', path));
      try {
        await cache.save(items.map((e) => e.toJson()).toList(), query);
      } on FileSystemException {
        /* A successful response remains usable when storage is full. */
      }
      return CatalogueResult(items);
    } on NotFoundException {
      return const CatalogueResult([]);
    } on NoConnectionException {
      final saved = await cache.read(query);
      if (saved == null) rethrow;
      try {
        return CatalogueResult(
          _parse(saved['items']),
          stale: true,
          savedAt: DateTime.parse(saved['savedAt'] as String),
        );
      } on FormatException {
        throw const BadResponseException('Повреждена дата кэша.');
      } on TypeError {
        throw const BadResponseException('Повреждён кэш каталога.');
      }
    }
  }
}
