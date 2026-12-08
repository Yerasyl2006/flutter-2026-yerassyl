import '../models/show_item.dart';
import 'show_page.dart';

abstract interface class ShowRepository {
  Future<ShowPage> search(String query);
  Future<ShowItem> getById(int id);
}
