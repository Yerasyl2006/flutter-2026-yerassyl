import '../models/screening.dart';

abstract interface class ScreeningRepository {
  Future<List<Screening>> getAll();
  Future<Screening> getById(String id);
  Future<Screening> create(Screening item);
  Future<Screening> update(Screening item);
  Future<void> delete(String id);
}
