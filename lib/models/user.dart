// models/user.dart - CREATE NEW FILE
class User {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final List<int> favoriteMovieIds;
  final DateTime createdAt;
  final DateTime lastLoginAt;

  User({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.favoriteMovieIds,
    required this.createdAt,
    required this.lastLoginAt,
  });
}