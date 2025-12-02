// models/favorite.dart - CREATE NEW FILE
class Favorite {
  final int movieId;
  final String title;
  final String posterPath;
  final double rating;
  final String releaseDate;
  final DateTime addedAt;

  Favorite({
    required this.movieId,
    required this.title,
    required this.posterPath,
    required this.rating,
    required this.releaseDate,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'movieId': movieId,
      'title': title,
      'posterPath': posterPath,
      'rating': rating,
      'releaseDate': releaseDate,
      'addedAt': addedAt.millisecondsSinceEpoch,
    };
  }

  factory Favorite.fromMap(Map<String, dynamic> map) {
    return Favorite(
      movieId: map['movieId'],
      title: map['title'],
      posterPath: map['posterPath'],
      rating: map['rating'],
      releaseDate: map['releaseDate'],
      addedAt: DateTime.fromMillisecondsSinceEpoch(map['addedAt']),
    );
  }
}