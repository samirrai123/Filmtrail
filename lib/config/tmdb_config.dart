// tmdb_config.dart - REPLACE ENTIRE FILE
class TMDBConfig {
  static const String apiKey = "8e4cac79cc77dd7fd069a7da61d1dfa0";

  static const String baseUrl = "https://api.themoviedb.org/3";
  static const String imageBaseUrl = "https://image.tmdb.org/t/p";

  static String getImageUrl(String path, {String size = 'w500'}) {
    if (path.isEmpty) return '';
    return '$imageBaseUrl/$size$path';
  }

  static bool get isApiKeyValid => apiKey.isNotEmpty && apiKey != "8e4cac79cc77dd7fd069a7da61d1dfa0";
}