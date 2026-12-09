import '../../../core/json_fields.dart';

class ShowRating {
  const ShowRating(this.average);
  final double? average;
  factory ShowRating.fromJson(Map<String, dynamic> j) => ShowRating(
    JsonFields.read<num?>(j, 'average', 'Show.rating')?.toDouble(),
  );
  factory ShowRating.fromOmdb(Map<String, dynamic> j) {
    final raw = JsonFields.read<String>(j, 'Value', 'OMDb.Ratings');
    if (raw == 'N/A') return const ShowRating(null);
    final parts = raw.split('/');
    final score = parts.length == 2 ? double.tryParse(parts.first) : null;
    if (score == null || parts.last != '10' || score < 0 || score > 10) {
      throw const FormatException('OMDb.Ratings.Value: неверная оценка');
    }
    return ShowRating(score);
  }
  Map<String, dynamic> toJson() => {'average': average};
  ShowRating copyWith({double? average}) => ShowRating(average ?? this.average);
}
