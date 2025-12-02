import '../config/tmdb_config.dart';

class Cast {
  final int id;
  final String name;
  final String character;
  final String profilePath;
  final int order;
  final int castId;

  Cast({
    required this.id,
    required this.name,
    required this.character,
    required this.profilePath,
    required this.order,
    required this.castId,
  });

  factory Cast.fromJson(Map<String, dynamic> json) {
    return Cast(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      character: json['character'] ?? '',
      profilePath: json['profile_path'] ?? '',
      order: json['order'] ?? 0,
      castId: json['cast_id'] ?? 0,
    );
  }

  String get profileUrl => TMDBConfig.getImageUrl(profilePath, size: 'w185');
  bool get hasProfileImage => profilePath.isNotEmpty; // ADD THIS GETTER
}