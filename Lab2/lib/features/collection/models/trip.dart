import '../../../core/json_fields.dart';

class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes = '',
    this.status = 'planned',
    this.rating = 0,
  });
  final String id, countryCode, countryName, notes, status;
  final DateTime startDate, endDate;
  final double budget;
  final int rating;
  int get durationDays => endDate.difference(startDate).inDays + 1;
  String get statusLabel => switch (status) {
    'visited' => 'Завершена',
    'booked' => 'Забронирована',
    _ => 'В планах',
  };
  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
    id: switch (j['id']) {
      String value => value,
      num value => value.toString(),
      _ => throw const FormatException('Trip.id: ожидается строка или число'),
    },
    countryCode: JsonFields.read<String>(j, 'countryCode', 'Trip'),
    countryName: JsonFields.read<String>(j, 'countryName', 'Trip'),
    startDate: JsonFields.date(j, 'startDate', 'Trip'),
    endDate: JsonFields.date(j, 'endDate', 'Trip'),
    budget: JsonFields.read<num>(j, 'budget', 'Trip').toDouble(),
    notes: JsonFields.read<String?>(j, 'notes', 'Trip') ?? '',
    status: JsonFields.read<String?>(j, 'status', 'Trip') ?? 'planned',
    rating: (JsonFields.read<num?>(j, 'rating', 'Trip') ?? 0).toInt(),
  );
  Map<String, Object?> toJson() => {
    'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'notes': notes,
    'status': status,
    'rating': rating,
  };
  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    String? status,
    int? rating,
  }) => Trip(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    countryName: countryName ?? this.countryName,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    status: status ?? this.status,
    rating: rating ?? this.rating,
  );
}
