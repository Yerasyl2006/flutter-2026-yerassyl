import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../data/trip_repository.dart';
import '../models/trip.dart';

class TripsNotifier extends ChangeNotifier {
  TripsNotifier(this.repository, {String initialFilter = 'all'})
    : filter = initialFilter;
  final TripRepository repository;
  List<Trip> _items = [];
  LoadState state = LoadState.loading;
  ApiException? error;
  bool busy = false, _disposed = false;
  String? deletingId;
  String filter;
  int _generation = 0;
  Future<void>? _pendingLoad;
  int get count => _items.length;
  List<Trip> get items {
    final result =
        _items.where((e) => filter == 'all' || e.status == filter).toList();
    result.sort((a, b) => a.startDate.compareTo(b.startDate));
    return List.unmodifiable(result);
  }

  void setFilter(String value) {
    filter = value;
    notifyListeners();
  }

  Future<void> load() {
    if (_disposed) return Future.value();
    final pending = _pendingLoad;
    if (pending != null) return pending;
    final work = _load(++_generation);
    _pendingLoad = work;
    return work.whenComplete(() {
      if (identical(_pendingLoad, work)) _pendingLoad = null;
    });
  }

  Future<void> _load(int generation) async {
    state = LoadState.loading;
    error = null;
    notifyListeners();
    try {
      final result = await repository.getAll();
      if (_disposed || generation != _generation) return;
      _items = result;
      state = _items.isEmpty ? LoadState.empty : LoadState.data;
    } on ApiException catch (e) {
      if (_disposed || generation != _generation) return;
      error = e;
      state = LoadState.error;
    }
    if (!_disposed) notifyListeners();
  }

  Future<Trip?> save(Trip trip) async {
    if (busy || _disposed) return null;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final loading = _pendingLoad;
      if (loading != null) await loading;
      final saved =
          trip.id.isEmpty
              ? await repository.create(trip)
              : await repository.update(trip);
      await load();
      return saved;
    } on ApiException catch (e) {
      error = e;
      return null;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> delete(String id) async {
    if (busy || _disposed) return false;
    busy = true;
    deletingId = id;
    error = null;
    notifyListeners();
    try {
      final loading = _pendingLoad;
      if (loading != null) await loading;
      await repository.delete(id);
      await load();
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      deletingId = null;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
