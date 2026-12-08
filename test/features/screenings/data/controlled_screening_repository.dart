import 'dart:async';
import 'package:campus_screen/features/screenings/data/fake_screening_repository.dart';
import 'package:campus_screen/features/screenings/models/screening.dart';

class ControlledScreeningRepository extends FakeScreeningRepository {
  Completer<void>? gate;
  int creates = 0;
  @override
  Future<Screening> create(Screening item) async {
    creates++;
    final waiting = gate;
    if (waiting != null) await waiting.future;
    return super.create(item);
  }
}
