import 'package:campus_screen/features/catalogue/data/fake_show_repository.dart';
import 'package:campus_screen/features/screenings/models/screening.dart';

final sampleShow = FakeShowRepository.examples.first;
Screening meeting({
  String id = '',
  int showId = 1,
  String status = 'planned',
  DateTime? start,
  DateTime? end,
}) => Screening(
  id: id,
  showId: showId,
  showTitle: 'Under the Dome',
  startsAt: start ?? DateTime(2027, 1, 10, 18),
  endsAt: end ?? DateTime(2027, 1, 10, 20),
  venue: 'Campus Hall',
  seats: 6,
  budget: 6000,
  status: status,
  notes: 'Club discussion',
);

const omdbMovie = <String, dynamic>{
  'Title': 'Guardians of the Galaxy Vol. 2',
  'imdbID': 'tt3896198',
  'Year': '2017',
  'Genre': 'Action, Adventure',
  'Runtime': '136 min',
  'Plot': 'The team travels across the galaxy.',
  'Poster': 'N/A',
  'Ratings': [
    {'Source': 'Internet Movie Database', 'Value': '7.6/10'},
  ],
  'Response': 'True',
};
