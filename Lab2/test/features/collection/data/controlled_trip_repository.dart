import 'dart:async';
import 'package:tripfolio/features/collection/data/fake_trip_repository.dart';
import 'package:tripfolio/features/collection/models/trip.dart';

class ControlledTripRepository extends FakeTripRepository {
  Completer<void>? createGate, deleteGate, loadGate;
  int createCalls = 0, deleteCalls = 0, loadCalls = 0;
  @override
  Future<Trip> create(Trip trip) async {
    createCalls++;
    final gate = createGate;
    if (gate != null) await gate.future;
    return super.create(trip);
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    final gate = deleteGate;
    if (gate != null) await gate.future;
    return super.delete(id);
  }

  @override
  Future<List<Trip>> getAll() async {
    loadCalls++;
    final gate = loadGate;
    if (gate != null) await gate.future;
    return super.getAll();
  }
}
