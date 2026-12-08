import '../../catalogue/models/show_item.dart';
import '../../../core/api/api_exception.dart';
import 'screening.dart';

class ScreeningProgram {
  const ScreeningProgram._(this.screening, this.show);
  final Screening screening;
  final ShowItem show;
  factory ScreeningProgram.join(Screening screening, ShowItem show) {
    if (screening.showId != show.id) {
      throw const BadResponseException(
        'ScreeningProgram.showId: несовпадение ресурсов',
      );
    }
    return ScreeningProgram._(screening, show);
  }
  String get heading => '${show.name} · ${screening.venue}';
}
