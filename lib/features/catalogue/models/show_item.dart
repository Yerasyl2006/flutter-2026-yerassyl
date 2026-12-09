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
  factory ShowItem.fromOmdb(Map<String, dynamic> j) {
    final imdb = JsonFields.read<String>(j, 'imdbID', 'OMDb');
    if (!RegExp(r'^tt[0-9]{7,}$').hasMatch(imdb)) {
      throw const FormatException('OMDb.imdbID: неверный формат');
    }
    String? optional(String field) {
      final value = JsonFields.read<String?>(j, field, 'OMDb');
      return value == null || value == 'N/A' ? null : value;
    }

    final ratings = JsonFields.read<List?>(j, 'Ratings', 'OMDb') ?? [];
    ShowRating rating = const ShowRating(null);
    for (final raw in ratings) {
      final item = raw as Map<String, dynamic>;
      if (item['Source'] == 'Internet Movie Database') {
        rating = ShowRating.fromOmdb(item);
      }
    }
    final genre = optional('Genre');
    final year = int.tryParse(
      (optional('Year') ?? '').split(RegExp('[^0-9]')).first,
    );
    return ShowItem(
      id: int.parse(imdb.substring(2)),
      name: JsonFields.read<String>(j, 'Title', 'OMDb'),
      genres: List.unmodifiable(
        genre == null ? <String>[] : genre.split(',').map((e) => e.trim()),
      ),
      rating: rating,
      url: 'https://www.imdb.com/title/$imdb/',
      summary: optional('Plot') ?? '',
      image: optional('Poster'),
      runtime: int.tryParse((optional('Runtime') ?? '').split(' ').first),
      premiered: year == null ? null : DateTime(year),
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
