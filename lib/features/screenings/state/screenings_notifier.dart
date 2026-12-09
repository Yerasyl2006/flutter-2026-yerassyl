import 'package:flutter/foundation.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../../catalogue/data/show_repository.dart';
import '../data/screening_repository.dart';
import '../models/screening.dart';
import '../models/screening_program.dart';

class ScreeningsNotifier extends ChangeNotifier {
  ScreeningsNotifier(this.repository, this.shows, {this.filter = 'all'});
  final ScreeningRepository repository;
  final ShowRepository shows;
  List<Screening> _all = [];
  LoadState state = LoadState.loading;
  ApiException? error;
  bool busy = false, _closed = false;
  String? deleting;
  String filter;
  Future<void>? _pending;
  int get count => _all.length;
  int get plannedCount => _all.where((e) => e.status == 'planned').length;
  int get completedCount => _all.where((e) => e.status == 'completed').length;
  double get plannedBudget => _all
      .where((e) => e.status == 'planned')
      .fold(0.0, (total, e) => total + e.budget);
  Screening? nextUpcoming(DateTime now) {
    final upcoming =
        _all
            .where((e) => e.status == 'planned' && !e.startsAt.isBefore(now))
            .toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  List<Screening> get items {
    final result =
        _all.where((e) => filter == 'all' || e.status == filter).toList()
          ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return List.unmodifiable(result);
  }

  void setFilter(String value) {
    filter = value;
    notifyListeners();
  }

  Future<void> load() {
    if (_closed) return Future.value();
    if (_pending != null) return _pending ?? Future.value();
    final task = _load();
    _pending = task;
    return task.whenComplete(() => _pending = null);
  }

  Future<void> _load() async {
    state = LoadState.loading;
    error = null;
    notifyListeners();
    try {
      final values = await repository.getAll();
      if (_closed) return;
      _all = values;
      state = values.isEmpty ? LoadState.empty : LoadState.data;
    } on ApiException catch (e) {
      if (_closed) return;
      error = e;
      state = LoadState.error;
    }
    if (!_closed) notifyListeners();
  }

  Future<Screening?> save(Screening value) async {
    if (busy || _closed) return null;
    busy = true;
    error = null;
    notifyListeners();
    try {
      final pending = _pending;
      if (pending != null) await pending;
      final result =
          value.id.isEmpty
              ? await repository.create(value)
              : await repository.update(value);
      await load();
      return result;
    } on ApiException catch (e) {
      error = e;
      return null;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<bool> remove(String id) async {
    if (busy || _closed) return false;
    busy = true;
    deleting = id;
    error = null;
    notifyListeners();
    try {
      final pending = _pending;
      if (pending != null) await pending;
      await repository.delete(id);
      await load();
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      deleting = null;
      if (!_closed) notifyListeners();
    }
  }

  Future<ScreeningProgram> program(String id) async {
    final screening = await repository.getById(id);
    final show = await shows.getById(screening.showId);
    return ScreeningProgram.join(screening, show);
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
