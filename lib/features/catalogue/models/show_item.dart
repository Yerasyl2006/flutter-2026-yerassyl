import '../../../core/json_fields.dart';
import 'show_rating.dart';

class ShowItem {
  const ShowItem({
    required this.id,
    required this.name,
    required this.genres,
    required this.rating,
    required this.url,
    this.summary = '',
    this.image,
    this.runtime,
    this.premiered,
  });
  final int id;
  final String name, summary, url;
  final List<String> genres;
  final ShowRating rating;
  final String? image;
  final int? runtime;
  final DateTime? premiered;
  String get plainSummary =>
      summary.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&');
  String get ratingLabel => rating.average?.toStringAsFixed(1) ?? 'Без оценки';
  factory ShowItem.fromJson(Map<String, dynamic> j) {
    final image = JsonFields.read<Map<String, dynamic>?>(j, 'image', 'Show');
    final premiere = JsonFields.read<String?>(j, 'premiered', 'Show');
    return ShowItem(
      id: JsonFields.read<num>(j, 'id', 'Show').toInt(),
      name: JsonFields.read<String>(j, 'name', 'Show'),
      genres: List.unmodifiable(
        JsonFields.read<List>(j, 'genres', 'Show').map((e) => e as String),
      ),
      rating: ShowRating.fromJson(
        JsonFields.read<Map<String, dynamic>>(j, 'rating', 'Show'),
      ),
      url: JsonFields.read<String>(j, 'url', 'Show'),
      summary: JsonFields.read<String?>(j, 'summary', 'Show') ?? '',
      image:
          image == null
              ? null
              : JsonFields.read<String?>(image, 'medium', 'Show.image'),
      runtime: JsonFields.read<num?>(j, 'runtime', 'Show')?.toInt(),
      premiered:
          premiere == null ? null : JsonFields.date(j, 'premiered', 'Show'),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'genres': genres,
    'rating': rating.toJson(),
    'url': url,
    'summary': summary,
    'image': image == null ? null : {'medium': image},
    'runtime': runtime,
    'premiered': premiered?.toIso8601String(),
  };
  ShowItem copyWith({
    int? id,
    String? name,
    List<String>? genres,
    ShowRating? rating,
    String? url,
    String? summary,
    String? image,
    int? runtime,
    DateTime? premiered,
  }) => ShowItem(
    id: id ?? this.id,
    name: name ?? this.name,
    genres: genres == null ? this.genres : List.unmodifiable(genres),
    rating: rating ?? this.rating,
    url: url ?? this.url,
    summary: summary ?? this.summary,
    image: image ?? this.image,
    runtime: runtime ?? this.runtime,
    premiered: premiered ?? this.premiered,
  );
}
