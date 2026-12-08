import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/api/api_exception.dart';
import '../models/screening.dart';
import 'screening_repository.dart';

class FakeScreeningRepository implements ScreeningRepository {
  FakeScreeningRepository({this.preferences}) {
    final raw = preferences?.getString('screenings');
    if (raw != null) {
      try {
        _items =
            (jsonDecode(raw) as List)
                .map((e) => Screening.fromJson(e as Map<String, dynamic>))
                .toList();
      } on FormatException {
        _corrupt = true;
      } on TypeError {
        _corrupt = true;
      }
    }
  }
  final SharedPreferences? preferences;
  List<Screening> _items = [];
  ApiException? nextError;
  bool _corrupt = false;
  int _next = 1;
  void _check() {
    if (_corrupt) {
      throw const BadResponseException('Screening.cache: повреждён JSON');
    }
    final e = nextError;
    nextError = null;
    if (e != null) throw e;
  }

  Future<void> _save(List<Screening> values) async {
    final result = await preferences?.setString(
      'screenings',
      jsonEncode(values.map((e) => e.toJson()).toList()),
    );
    if (result == false) {
      throw const ValidationException('Не удалось сохранить встречу.');
    }
    _items = List.of(values);
  }

  @override
  Future<List<Screening>> getAll() async {
    _check();
    return List.unmodifiable(_items);
  }

  @override
  Future<Screening> getById(String id) async {
    _check();
    final match = _items.where((e) => e.id == id);
    if (match.isEmpty) throw const NotFoundException();
    return match.first;
  }

  @override
  Future<Screening> create(Screening item) async {
    _check();
    while (_items.any((e) => e.id == 'local-$_next')) {
      _next++;
    }
    final saved = item.copyWith(id: 'local-${_next++}');
    await _save([..._items, saved]);
    return saved;
  }

  @override
  Future<Screening> update(Screening item) async {
    await getById(item.id);
    await _save(_items.map((e) => e.id == item.id ? item : e).toList());
    return item;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    await _save(_items.where((e) => e.id != id).toList());
  }
}
