// tmdb_service.dart - REPLACE ENTIRE FILE
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/tmdb_config.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../models/cast.dart';

class TMDbService {
  static const int _timeoutSeconds = 10;
  static final Map<String, List<Movie>> _cache = {};

  static bool get isApiKeyConfigured => TMDBConfig.apiKey.isNotEmpty && TMDBConfig.apiKey != "YOUR_ACTUAL_TMDB_API_KEY_HERE";

  final List<Movie> _mockMovies = [
    Movie(
      id: 550,
      title: 'Fight Club',
      overview: 'A ticking-time-bomb insomniac and a slippery soap salesman channel primal male aggression into a shocking new form of therapy.',
      posterPath: '/bptfVGEQuv6vDTIMVCHjJ9Dz8PX.jpg',
      backdropPath: '/87hTDiay2N2qWyX4Ds7ybXi9h8I.jpg',
      voteAverage: 8.4,
      voteCount: 26267,
      releaseDate: '1999-10-15',
      genreIds: [18],
      adult: false,
      originalLanguage: 'en',
      originalTitle: 'Fight Club',
      popularity: 78.789,
    ),
    Movie(
      id: 680,
      title: 'Pulp Fiction',
      overview: 'A burger-loving hit man, his philosophical partner, a drug-addled gangster\'s moll and a washed-up boxer converge in this sprawling, comedic crime caper.',
      posterPath: '/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg',
      backdropPath: '/4cDFJr4HnXN5AdPw4AKrmLlMWdO.jpg',
      voteAverage: 8.5,
      voteCount: 25767,
      releaseDate: '1994-09-10',
      genreIds: [53, 80],
      adult: false,
      originalLanguage: 'en',
      originalTitle: 'Pulp Fiction',
      popularity: 82.123,
    ),
    Movie(
      id: 13,
      title: 'Forrest Gump',
      overview: 'A man with a low IQ has accomplished great things in his life and been present during significant historic events.',
      posterPath: '/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg',
      backdropPath: '/7c9UVPPiTPltouxRVY6N9uugaVA.jpg',
      voteAverage: 8.5,
      voteCount: 24867,
      releaseDate: '1994-06-23',
      genreIds: [35, 18, 10749],
      adult: false,
      originalLanguage: 'en',
      originalTitle: 'Forrest Gump',
      popularity: 76.456,
    ),
    Movie(
      id: 155,
      title: 'The Dark Knight',
      overview: 'Batman raises the stakes in his war on crime with the help of Lt. Jim Gordon and District Attorney Harvey Dent.',
      posterPath: '/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
      backdropPath: '/hqkIcbrOHL86UncnHIsHVcVmzue.jpg',
      voteAverage: 8.5,
      voteCount: 30267,
      releaseDate: '2008-07-16',
      genreIds: [28, 80, 18, 53],
      adult: false,
      originalLanguage: 'en',
      originalTitle: 'The Dark Knight',
      popularity: 89.123,
    ),
    Movie(
      id: 238,
      title: 'The Godfather',
      overview: 'Spanning the years 1945 to 1955, a chronicle of the fictional Italian-American Corleone crime family.',
      posterPath: '/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
      backdropPath: '/tmU7GeKVybMWFButWEGl2M4GeiP.jpg',
      voteAverage: 8.7,
      voteCount: 17867,
      releaseDate: '1972-03-14',
      genreIds: [18, 80],
      adult: false,
      originalLanguage: 'en',
      originalTitle: 'The Godfather',
      popularity: 92.456,
    ),
  ];

  List<Movie> _getMockMovies() {
    return _mockMovies;
  }

  Future<List<Movie>> getTrendingMovies() async {
    if (_cache.containsKey('trending')) {
      return _cache['trending']!;
    }

    try {
      if (!isApiKeyConfigured) {
        print('⚠️ API Key not configured - using mock data');
        final movies = _getMockMovies();
        _cache['trending'] = movies;
        return movies;
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/trending/movie/week?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        final movies = results.map((movie) => Movie.fromJson(movie)).toList();
        _cache['trending'] = movies;
        print('✅ Loaded ${movies.length} trending movies from API');
        return movies;
      } else {
        print('❌ API Error: HTTP ${response.statusCode} - ${response.body}');
        throw Exception('HTTP ${response.statusCode} - Failed to load trending movies');
      }
    } catch (e) {
      print('❌ Network Error: $e');
      print('🔄 Using mock data as fallback');
      final movies = _getMockMovies();
      _cache['trending'] = movies;
      return movies;
    }
  }

  Future<List<Movie>> getPopularMovies() async {
    if (_cache.containsKey('popular')) {
      return _cache['popular']!;
    }

    try {
      if (!isApiKeyConfigured) {
        final movies = _getMockMovies();
        _cache['popular'] = movies;
        return movies;
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/movie/popular?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        final movies = results.map((movie) => Movie.fromJson(movie)).toList();
        _cache['popular'] = movies;
        return movies;
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      final movies = _getMockMovies();
      _cache['popular'] = movies;
      return movies;
    }
  }

  Future<List<Movie>> getTopRatedMovies() async {
    if (_cache.containsKey('top_rated')) {
      return _cache['top_rated']!;
    }

    try {
      if (!isApiKeyConfigured) {
        final movies = _getMockMovies();
        _cache['top_rated'] = movies;
        return movies;
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/movie/top_rated?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        final movies = results.map((movie) => Movie.fromJson(movie)).toList();
        _cache['top_rated'] = movies;
        return movies;
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      final movies = _getMockMovies();
      _cache['top_rated'] = movies;
      return movies;
    }
  }

  Future<List<Movie>> getUpcomingMovies() async {
    if (_cache.containsKey('upcoming')) {
      return _cache['upcoming']!;
    }

    try {
      if (!isApiKeyConfigured) {
        final movies = _getMockMovies();
        _cache['upcoming'] = movies;
        return movies;
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/movie/upcoming?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        final movies = results.map((movie) => Movie.fromJson(movie)).toList();
        _cache['upcoming'] = movies;
        return movies;
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      final movies = _getMockMovies();
      _cache['upcoming'] = movies;
      return movies;
    }
  }

  Future<MovieDetail> getMovieDetail(int movieId) async {
    try {
      if (!isApiKeyConfigured) {
        final mockMovie = _mockMovies.firstWhere((m) => m.id == movieId, orElse: () => _mockMovies[0]);
        return MovieDetail(
          id: mockMovie.id,
          title: mockMovie.title,
          overview: mockMovie.overview,
          posterPath: mockMovie.posterPath,
          backdropPath: mockMovie.backdropPath,
          voteAverage: mockMovie.voteAverage,
          voteCount: mockMovie.voteCount,
          releaseDate: mockMovie.releaseDate,
          runtime: 139,
          genres: [Genre(id: 18, name: 'Drama')],
          adult: mockMovie.adult,
          originalLanguage: mockMovie.originalLanguage,
          originalTitle: mockMovie.originalTitle,
          popularity: mockMovie.popularity,
          status: 'Released',
          tagline: 'Classic Movie',
          budget: 0,
          revenue: 0,
        );
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/movie/$movieId?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MovieDetail.fromJson(data);
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      final mockMovie = _mockMovies.firstWhere((m) => m.id == movieId, orElse: () => _mockMovies[0]);
      return MovieDetail(
        id: mockMovie.id,
        title: mockMovie.title,
        overview: mockMovie.overview,
        posterPath: mockMovie.posterPath,
        backdropPath: mockMovie.backdropPath,
        voteAverage: mockMovie.voteAverage,
        voteCount: mockMovie.voteCount,
        releaseDate: mockMovie.releaseDate,
        runtime: 139,
        genres: [Genre(id: 18, name: 'Drama')],
        adult: mockMovie.adult,
        originalLanguage: mockMovie.originalLanguage,
        originalTitle: mockMovie.originalTitle,
        popularity: mockMovie.popularity,
        status: 'Released',
        tagline: 'Classic Movie',
        budget: 0,
        revenue: 0,
      );
    }
  }

  Future<List<Cast>> getMovieCast(int movieId) async {
    try {
      if (!isApiKeyConfigured) {
        return [
          Cast(
            id: 1,
            name: 'Brad Pitt',
            character: 'Tyler Durden',
            profilePath: '/p1Fde0E2fLV2Nstq1h3YQ2Yt6iH.jpg',
            order: 0,
            castId: 1,
          ),
          Cast(
            id: 2,
            name: 'Edward Norton',
            character: 'Narrator',
            profilePath: '/5XBzD5WuTyVQZeS4VI25z2moMeY.jpg',
            order: 1,
            castId: 2,
          ),
        ];
      }

      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/movie/$movieId/credits?api_key=${TMDBConfig.apiKey}'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> cast = data['cast'] ?? [];
        return cast.take(10).map((actor) => Cast.fromJson(actor)).toList();
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      return [
        Cast(
          id: 1,
          name: 'Brad Pitt',
          character: 'Tyler Durden',
          profilePath: '/p1Fde0E2fLV2Nstq1h3YQ2Yt6iH.jpg',
          order: 0,
          castId: 1,
        ),
        Cast(
          id: 2,
          name: 'Edward Norton',
          character: 'Narrator',
          profilePath: '/5XBzD5WuTyVQZeS4VI25z2moMeY.jpg',
          order: 1,
          castId: 2,
        ),
      ];
    }
  }

  Future<List<Movie>> searchMovies(String query) async {
    try {
      if (!isApiKeyConfigured) {
        return _mockMovies.where((movie) =>
            movie.title.toLowerCase().contains(query.toLowerCase())
        ).toList();
      }

      final encodedQuery = Uri.encodeComponent(query);
      final response = await http.get(
        Uri.parse('${TMDBConfig.baseUrl}/search/movie?api_key=${TMDBConfig.apiKey}&query=$encodedQuery'),
      ).timeout(const Duration(seconds: _timeoutSeconds));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];
        return results.map((movie) => Movie.fromJson(movie)).toList();
      } else {
        throw Exception('HTTP ${response.statusCode}');
      }
    } catch (e) {
      return _mockMovies.where((movie) =>
          movie.title.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }

  static void clearCache() {
    _cache.clear();
  }
}