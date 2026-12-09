import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../data/show_repository.dart';
import '../models/show_item.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(
    this.repository, {
    this.debounce = const Duration(milliseconds: 400),
  });
  final ShowRepository repository;
  final Duration debounce;
  List<ShowItem> items = [];
  LoadState state = LoadState.loading;
  ApiException? error;
  bool stale = false;
  DateTime? savedAt;
  String query = '';
  int _request = 0;
  bool _closed = false;
  Timer? _timer;
  Future<void>? _pending;
  String? _pendingQuery;
  bool get busy => state == LoadState.loading;
  void search(String value) {
    query = value;
    _timer?.cancel();
    _request++;
    _pending = null;
    _pendingQuery = null;
    _timer = Timer(debounce, () => unawaited(load(value)));
  }

  Future<void> load([String? value]) {
    if (_closed) return Future.value();
    _timer?.cancel();
    final q = value ?? query;
    if (_pending != null && q == _pendingQuery) {
      return _pending ?? Future.value();
    }
    query = q;
    _pendingQuery = q;
    final generation = ++_request;
    final work = _fetch(q, generation);
    _pending = work;
    return work.whenComplete(() {
      if (generation == _request) {
        _pending = null;
        _pendingQuery = null;
      }
    });
  }

  Future<void> _fetch(String value, int generation) async {
    state = LoadState.loading;
    error = null;
    stale = false;
    savedAt = null;
    notifyListeners();
    try {
      final page = await repository.search(value);
      if (_closed || generation != _request) return;
      items = page.items;
      stale = page.stale;
      savedAt = page.savedAt;
      state = items.isEmpty ? LoadState.empty : LoadState.data;
    } on ApiException catch (e) {
      if (_closed || generation != _request) return;
      error = e;
      state = LoadState.error;
    }
    if (!_closed) notifyListeners();
  }

  Future<ShowItem> details(int id) => repository.getById(id);

  @override
  void dispose() {
    _closed = true;
    _request++;
    _timer?.cancel();
    super.dispose();
  }
}
