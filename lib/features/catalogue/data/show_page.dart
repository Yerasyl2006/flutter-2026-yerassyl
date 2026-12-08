import '../models/show_item.dart';

class ShowPage {
  const ShowPage(this.items, {this.stale = false, this.savedAt});
  final List<ShowItem> items;
  final bool stale;
  final DateTime? savedAt;
}
