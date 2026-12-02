import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/api/api_exception.dart';
import '../models/trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.preferences}) {
    final saved = preferences?.getString('demo_trips');
    if (saved != null) {
      try {
        _items.addAll(
          (jsonDecode(saved) as List).map(
            (e) => Trip.fromJson(e as Map<String, dynamic>),
          ),
        );
      } on FormatException {
        _corrupt = true;
      } on TypeError {
        _corrupt = true;
      }
    }
  }
  final SharedPreferences? preferences;
  final List<Trip> _items = [];
  bool _corrupt = false;
  int _next = 1;
  ApiException? nextError;
  void _check() {
    if (_corrupt) {
      throw const BadResponseException(
        'Повреждены сохранённые демонстрационные поездки.',
      );
    }
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }

  Future<void> _persist(List<Trip> next) async {
    final ok = await preferences?.setString(
      'demo_trips',
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
    if (ok == false) {
      throw const ValidationException('Не удалось сохранить поездку.');
    }
    _items
      ..clear()
      ..addAll(next);
  }

  @override
  Future<List<Trip>> getAll() async {
    _check();
    return List.unmodifiable(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    _check();
    final found = _items.where((e) => e.id == id);
    if (found.isEmpty) throw const NotFoundException();
    return found.first;
  }

  @override
  Future<Trip> create(Trip trip) async {
    _check();
    while (_items.any((e) => e.id == 'demo-$_next')) {
      _next++;
    }
    final saved = trip.copyWith(id: 'demo-${_next++}');
    await _persist([..._items, saved]);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await getById(trip.id);
    await _persist(_items.map((e) => e.id == trip.id ? trip : e).toList());
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    await _persist(_items.where((e) => e.id != id).toList());
  }
}
