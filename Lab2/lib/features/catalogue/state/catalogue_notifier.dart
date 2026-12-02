import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../data/country_repository.dart';
import '../models/country.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this.repository);
  final CountryRepository repository;
  List<Country> items = [];
  LoadState state = LoadState.loading;
  ApiException? error;
  String query = '';
  bool stale = false;
  DateTime? savedAt;
  int _generation = 0;
  bool _disposed = false;
  Future<void>? _pending;
  String? _loadingQuery;
  bool get busy => state == LoadState.loading;
  Future<void> load([String? search]) {
    if (_disposed) return Future.value();
    final next = search ?? query;
    final pending = _pending;
    if (pending != null && next == _loadingQuery) return pending;
    query = next;
    _loadingQuery = next;
    final generation = ++_generation;
    final work = _load(generation, next);
    _pending = work;
    return work.whenComplete(() {
      if (generation == _generation) {
        _pending = null;
        _loadingQuery = null;
      }
    });
  }

  Future<void> _load(int generation, String search) async {
    state = LoadState.loading;
    error = null;
    stale = false;
    savedAt = null;
    notifyListeners();
    try {
      final result = await repository.search(search);
      if (_disposed || generation != _generation) return;
      items = result.items;
      stale = result.stale;
      savedAt = result.savedAt;
      state = items.isEmpty ? LoadState.empty : LoadState.data;
    } on ApiException catch (e) {
      if (_disposed || generation != _generation) return;
      error = e;
      state = LoadState.error;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
