// movie_provider.dart - ENTIRE FILE
import 'package:flutter/foundation.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../models/cast.dart';
import '../services/tmdb_service.dart';

class MovieProvider extends ChangeNotifier {
  final TMDbService _tmdbService = TMDbService();

  // Movie lists
  List<Movie> _trendingMovies = [];
  List<Movie> _popularMovies = [];
  List<Movie> _topRatedMovies = [];
  List<Movie> _upcomingMovies = [];
  List<Movie> _searchResults = [];

  // Selected movie details
  MovieDetail? _selectedMovie;
  List<Cast> _movieCast = [];

  // Loading states
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Movie> get trendingMovies => _trendingMovies;
  List<Movie> get popularMovies => _popularMovies;
  List<Movie> get topRatedMovies => _topRatedMovies;
  List<Movie> get upcomingMovies => _upcomingMovies;
  List<Movie> get searchResults => _searchResults;
  MovieDetail? get selectedMovie => _selectedMovie;
  List<Cast> get movieCast => _movieCast;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;
  bool get hasData => _trendingMovies.isNotEmpty;

  // Initialize all movie data - FAST VERSION
  Future<void> initializeData() async {
    if (hasData) return; // Don't reload if we already have data

    _setLoading(true);

    // Load all categories in parallel for maximum speed
    await Future.wait([
      _loadTrendingMovies(),
      _loadPopularMovies(),
      _loadTopRatedMovies(),
      _loadUpcomingMovies(),
    ], eagerError: false); // Don't stop if one fails

    _setLoading(false);
  }

  // Individual load methods that don't throw errors
  Future<void> _loadTrendingMovies() async {
    try {
      _trendingMovies = await _tmdbService.getTrendingMovies();
    } catch (e) {
      // Silently fail - we have mock data as fallback
    }
  }

  Future<void> _loadPopularMovies() async {
    try {
      _popularMovies = await _tmdbService.getPopularMovies();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _loadTopRatedMovies() async {
    try {
      _topRatedMovies = await _tmdbService.getTopRatedMovies();
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> _loadUpcomingMovies() async {
    try {
      _upcomingMovies = await _tmdbService.getUpcomingMovies();
    } catch (e) {
      // Silently fail
    }
  }

  // ADD THIS METHOD
  Future<void> fetchPopularMovies() async {
    try {
      _popularMovies = await _tmdbService.getPopularMovies();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchMovieDetail(int movieId) async {
    _setLoading(true);
    try {
      _selectedMovie = await _tmdbService.getMovieDetail(movieId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> fetchMovieCast(int movieId) async {
    try {
      _movieCast = await _tmdbService.getMovieCast(movieId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> searchMovies(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      _searchResults = await _tmdbService.searchMovies(query);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _searchResults = [];
    } finally {
      _setLoading(false);
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  void clearSelectedMovie() {
    _selectedMovie = null;
    _movieCast = [];
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}