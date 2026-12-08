import '../../../core/json_fields.dart';

class Screening {
  const Screening({
    required this.id,
    required this.showId,
    required this.showTitle,
    required this.startsAt,
    required this.endsAt,
    required this.venue,
    required this.seats,
    required this.budget,
    this.notes,
    this.status = 'planned',
    this.score = 0,
  });
  final String id, showTitle, venue, status;
  final int showId, seats, score;
  final DateTime startsAt, endsAt;
  final double budget;
  final String? notes;
  int get durationMinutes => endsAt.difference(startsAt).inMinutes;
  double get costPerPerson => seats == 0 ? 0 : budget / seats;
  String get statusLabel => switch (status) {
    'completed' => 'Завершена',
    'cancelled' => 'Отменена',
    _ => 'Запланирована',
  };
  factory Screening.fromJson(Map<String, dynamic> j) => Screening(
    id: switch (j['id']) {
      String s => s,
      num n => n.toString(),
      _ => throw const FormatException('Screening.id: неверный тип'),
    },
    showId: JsonFields.read<num>(j, 'showId', 'Screening').toInt(),
    showTitle: JsonFields.read<String>(j, 'showTitle', 'Screening'),
    startsAt: JsonFields.date(j, 'startsAt', 'Screening'),
    endsAt: JsonFields.date(j, 'endsAt', 'Screening'),
    venue: JsonFields.read<String>(j, 'venue', 'Screening'),
    seats: JsonFields.read<num>(j, 'seats', 'Screening').toInt(),
    budget: JsonFields.read<num>(j, 'budget', 'Screening').toDouble(),
    notes: JsonFields.read<String?>(j, 'notes', 'Screening'),
    status: JsonFields.read<String?>(j, 'status', 'Screening') ?? 'planned',
    score: (JsonFields.read<num?>(j, 'score', 'Screening') ?? 0).toInt(),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'showId': showId,
    'showTitle': showTitle,
    'startsAt': startsAt.toIso8601String(),
    'endsAt': endsAt.toIso8601String(),
    'venue': venue,
    'seats': seats,
    'budget': budget,
    'notes': notes,
    'status': status,
    'score': score,
  };
  Screening copyWith({
    String? id,
    int? showId,
    String? showTitle,
    DateTime? startsAt,
    DateTime? endsAt,
    String? venue,
    int? seats,
    double? budget,
    String? notes,
    String? status,
    int? score,
  }) => Screening(
    id: id ?? this.id,
    showId: showId ?? this.showId,
    showTitle: showTitle ?? this.showTitle,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    venue: venue ?? this.venue,
    seats: seats ?? this.seats,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    score: score ?? this.score,
  );
}
