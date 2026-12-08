import '../../../core/json_fields.dart';

class ShowRating {
  const ShowRating(this.average);
  final double? average;
  factory ShowRating.fromJson(Map<String, dynamic> j) => ShowRating(
    JsonFields.read<num?>(j, 'average', 'Show.rating')?.toDouble(),
  );
  Map<String, dynamic> toJson() => {'average': average};
  ShowRating copyWith({double? average}) => ShowRating(average ?? this.average);
}
