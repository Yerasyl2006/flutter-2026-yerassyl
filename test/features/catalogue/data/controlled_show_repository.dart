import 'package:campus_screen/features/catalogue/data/show_repository.dart';
import 'package:campus_screen/features/catalogue/data/show_page.dart';
import 'package:campus_screen/features/catalogue/models/show_item.dart';

class ControlledShowRepository implements ShowRepository {
  ControlledShowRepository(this.respond);
  final Future<ShowPage> Function(String) respond;
  final List<String> calls = [];
  @override
  Future<ShowPage> search(String q) {
    calls.add(q);
    return respond(q);
  }

  @override
  Future<ShowItem> getById(int id) async => throw UnimplementedError();
}
