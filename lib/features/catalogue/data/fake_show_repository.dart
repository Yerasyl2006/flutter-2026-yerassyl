import '../../../core/api/api_exception.dart';
import '../models/show_item.dart';
import '../models/show_rating.dart';
import 'show_repository.dart';
import 'show_page.dart';

class FakeShowRepository implements ShowRepository {
  ApiException? nextError;
  static const examples = [
    ShowItem(
      id: 1,
      name: 'Under the Dome',
      genres: ['Drama', 'Science Fiction'],
      rating: ShowRating(6.6),
      url: 'https://www.tvmaze.com/shows/1/under-the-dome',
      runtime: 60,
      summary: 'Небольшой город оказывается под загадочным прозрачным куполом.',
    ),
    ShowItem(
      id: 82,
      name: 'Game of Thrones',
      genres: ['Drama', 'Fantasy'],
      rating: ShowRating(8.9),
      url: 'https://www.tvmaze.com/shows/82/game-of-thrones',
      runtime: 60,
      summary:
          'Великие дома борются за власть в мире, где возвращается древняя угроза.',
    ),
    ShowItem(
      id: 169,
      name: 'Breaking Bad',
      genres: ['Drama', 'Crime'],
      rating: ShowRating(9.2),
      url: 'https://www.tvmaze.com/shows/169/breaking-bad',
      runtime: 60,
      summary:
          'История выбора, последствий и перемен в жизни школьного учителя.',
    ),
    ShowItem(
      id: 526,
      name: 'Sherlock',
      genres: ['Crime', 'Mystery'],
      rating: ShowRating(8.8),
      url: 'https://www.tvmaze.com/shows/526/sherlock',
      runtime: 90,
      summary: 'Современный Лондон и расследования знаменитого детектива.',
    ),
    ShowItem(
      id: 431,
      name: 'Friends',
      genres: ['Comedy'],
      rating: ShowRating(8.5),
      url: 'https://www.tvmaze.com/shows/431/friends',
      runtime: 30,
      summary: 'Шестеро друзей, работа, отношения и встречи в любимой кофейне.',
    ),
    ShowItem(
      id: 305,
      name: 'Black Mirror',
      genres: ['Drama', 'Science Fiction'],
      rating: ShowRating(null),
      url: 'https://www.tvmaze.com/shows/305/black-mirror',
      summary: 'Самостоятельные истории о технологиях и человеческих решениях.',
    ),
  ];
  void _check() {
    final failure = nextError;
    nextError = null;
    if (failure != null) throw failure;
  }

  @override
  Future<ShowPage> search(String query) async {
    _check();
    return ShowPage(
      List.unmodifiable(
        examples.where(
          (e) => e.name.toLowerCase().contains(query.trim().toLowerCase()),
        ),
      ),
    );
  }

  @override
  Future<ShowItem> getById(int id) async {
    _check();
    final found = examples.where((e) => e.id == id);
    if (found.isEmpty) throw const NotFoundException();
    return found.first;
  }
}
