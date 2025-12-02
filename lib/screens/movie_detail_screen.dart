// movie_detail_screen.dart - COMPLETE UPDATED FILE
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/movie_provider.dart';
import '../providers/auth_provider.dart';
import '../services/database_service.dart';
import '../models/movie_detail.dart';
import '../widgets/movie_card.dart';
import '../widgets/cast_card.dart';
import '../theme/app_theme.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  bool _isFavorite = false;
  bool _showFullOverview = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMovieData();
      _checkIfFavorite();
    });
  }

  Future<void> _loadMovieData() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    await Future.wait([
      movieProvider.fetchMovieDetail(widget.movieId),
      movieProvider.fetchMovieCast(widget.movieId),
    ]);
  }

  Future<void> _checkIfFavorite() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated || authProvider.currentUserId == null) {
      setState(() {
        _isFavorite = false;
      });
      return;
    }

    final databaseService = Provider.of<DatabaseService>(context, listen: false);
    final isFavorite = await databaseService.isMovieFavorite(
        authProvider.currentUserId!,
        widget.movieId
    );
    setState(() {
      _isFavorite = isFavorite;
    });
  }

  Widget _buildRatingSection(MovieDetail movie) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryYellow.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // Main Rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star_rounded,
                color: AppTheme.primaryYellow,
                size: 32,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.voteAverage.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '/10',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${movie.voteCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Votes',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Rating Bar
          _buildRatingBar(movie.voteAverage),
          const SizedBox(height: 8),

          // Rating Description
          _buildRatingDescription(movie.voteAverage),
        ],
      ),
    );
  }

  Widget _buildRatingBar(double rating) {
    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        children: [
          Expanded(
            flex: (rating * 10).round(),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryYellow, AppTheme.accentRed],
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Expanded(
            flex: 100 - (rating * 10).round(),
            child: const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingDescription(double rating) {
    String description;
    Color color;

    if (rating >= 8.0) {
      description = 'Excellent ★';
      color = Colors.green;
    } else if (rating >= 7.0) {
      description = 'Very Good';
      color = Colors.lightGreen;
    } else if (rating >= 6.0) {
      description = 'Good';
      color = AppTheme.primaryYellow;
    } else if (rating >= 5.0) {
      description = 'Average';
      color = Colors.orange;
    } else {
      description = 'Below Average';
      color = AppTheme.accentRed;
    }

    return Text(
      description,
      style: TextStyle(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildGenreChips(List<Genre> genres) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Genres',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: genres.map((genre) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accentRed, AppTheme.primaryYellow],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentRed.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                genre.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMovieDetails(MovieDetail movie) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Movie Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow('Release Date', _formatDate(movie.releaseDate)),
          _buildDetailRow('Runtime', movie.runtimeText),
          _buildDetailRow('Status', movie.status),
          _buildDetailRow('Original Language', movie.originalLanguage.toUpperCase()),
          if (movie.budget > 0) _buildDetailRow('Budget', _formatCurrency(movie.budget)),
          if (movie.revenue > 0) _buildDetailRow('Revenue', _formatCurrency(movie.revenue)),
          if (movie.tagline.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryYellow.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryYellow.withOpacity(0.3)),
              ),
              child: Text(
                '"${movie.tagline}"',
                style: const TextStyle(
                  color: AppTheme.primaryYellow,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateTime.parse(date);
      return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
    } catch (e) {
      return date;
    }
  }

  String _formatCurrency(int amount) {
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '\$$amount';
  }

  Widget _buildOverviewSection(MovieDetail movie) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          movie.overview.isNotEmpty ? movie.overview : 'No overview available.',
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 16,
            height: 1.6,
          ),
          maxLines: _showFullOverview ? null : 4,
          overflow: _showFullOverview ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        if (movie.overview.length > 200) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                _showFullOverview = !_showFullOverview;
              });
            },
            child: Text(
              _showFullOverview ? 'Show Less' : 'Read More',
              style: const TextStyle(
                color: AppTheme.accentRed,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(MovieDetail movie) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (!authProvider.isAuthenticated || authProvider.currentUserId == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Please login to add favorites'),
                          backgroundColor: AppTheme.accentRed,
                          action: SnackBarAction(
                            label: 'Login',
                            textColor: Colors.white,
                            onPressed: () {
                              Navigator.of(context).pushReplacementNamed('/login');
                            },
                          ),
                        ),
                      );
                      return;
                    }

                    final databaseService = Provider.of<DatabaseService>(context, listen: false);

                    if (_isFavorite) {
                      await databaseService.deleteMovie(
                          authProvider.currentUserId!,
                          movie.id
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Removed ${movie.title} from favorites'),
                          backgroundColor: AppTheme.accentRed,
                        ),
                      );
                    } else {
                      final movieToSave = {
                        'id': movie.id,
                        'title': movie.title,
                        'posterPath': movie.posterPath,
                        'voteAverage': movie.voteAverage,
                        'releaseDate': movie.releaseDate,
                      };
                      await databaseService.saveMovie(
                          authProvider.currentUserId!,
                          movieToSave
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Added ${movie.title} to favorites'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }

                    setState(() {
                      _isFavorite = !_isFavorite;
                    });
                  },
                  icon: Icon(
                    _isFavorite ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                  ),
                  label: Text(_isFavorite ? 'In Favorites' : 'Add to Favorites'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isFavorite ? Colors.green : AppTheme.accentRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (movie.homepage != null && movie.homepage!.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // In a real app, you'd launch the URL
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Opening ${movie.homepage}'),
                      backgroundColor: AppTheme.primaryYellow,
                    ),
                  );
                },
                icon: const Icon(Icons.language, size: 18),
                label: const Text('Official Website'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryYellow,
                  side: const BorderSide(color: AppTheme.primaryYellow),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: Consumer<MovieProvider>(
        builder: (context, movieProvider, child) {
          final movie = movieProvider.selectedMovie;

          if (movieProvider.isLoading && movie == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.accentRed),
            );
          }

          if (movie == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.white54),
                  const SizedBox(height: 16),
                  const Text(
                    'Movie not found',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentRed,
                    ),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                stretch: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background Image
                      CachedNetworkImage(
                        imageUrl: movie.backdropUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppTheme.surfaceBackground,
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.surfaceBackground,
                          child: const Icon(
                            Icons.movie_outlined,
                            size: 80,
                            color: AppTheme.primaryYellow,
                          ),
                        ),
                      ),
                      // Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.transparent,
                              AppTheme.darkBackground.withOpacity(0.9),
                              AppTheme.darkBackground,
                            ],
                          ),
                        ),
                      ),
                      // Content
                      Positioned(
                        left: 20,
                        bottom: 100,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Poster
                            Hero(
                              tag: 'movie-${movie.id}',
                              child: Container(
                                width: 120,
                                height: 180,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black,
                                      blurRadius: 10,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: movie.posterUrl,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: AppTheme.surfaceBackground,
                                    ),
                                    errorWidget: (context, url, error) => Container(
                                      color: AppTheme.surfaceBackground,
                                      child: const Icon(
                                        Icons.movie_outlined,
                                        size: 40,
                                        color: AppTheme.primaryYellow,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            // Movie Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    movie.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 10,
                                          color: Colors.black,
                                        ),
                                      ],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${movie.year} • ${movie.runtimeText} • ${movie.originalLanguage.toUpperCase()}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: movie.genres.take(3).map((genre) {
                                      return Chip(
                                        label: Text(
                                          genre.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                        backgroundColor: AppTheme.accentRed.withOpacity(0.8),
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Action Buttons
                      _buildActionButtons(movie),
                      const SizedBox(height: 24),

                      // Rating Section
                      _buildRatingSection(movie),
                      const SizedBox(height: 24),

                      // Overview
                      _buildOverviewSection(movie),
                      const SizedBox(height: 24),

                      // Genres
                      _buildGenreChips(movie.genres),
                      const SizedBox(height: 24),

                      // Movie Details
                      _buildMovieDetails(movie),
                      const SizedBox(height: 24),

                      // Cast
                      const Text(
                        'Cast',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 160,
                        child: movieProvider.movieCast.isEmpty
                            ? const Center(
                          child: Text(
                            'No cast information available',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                            : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movieProvider.movieCast.length,
                          itemBuilder: (context, index) {
                            final cast = movieProvider.movieCast[index];
                            return CastCard(cast: cast);
                          },
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Similar Movies
                      const Text(
                        'More Like This',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        child: movieProvider.popularMovies.isEmpty
                            ? const Center(
                          child: Text(
                            'No similar movies available',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        )
                            : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: movieProvider.popularMovies.take(10).length,
                          itemBuilder: (context, index) {
                            final similarMovie = movieProvider.popularMovies[index];
                            return MovieCard(
                              movie: similarMovie,
                              onTap: () {
                                Navigator.of(context).pushReplacementNamed(
                                  '/movie-detail',
                                  arguments: similarMovie.id,
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}