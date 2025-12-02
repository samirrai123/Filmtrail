// home_screen.dart - COMPLETE UPDATED FILE
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/movie_provider.dart';
import '../providers/auth_provider.dart';
import '../models/movie.dart';
import '../widgets/movie_card.dart';
import '../widgets/section_header.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  int _currentBanner = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMovies();
    });
    _startAutoScroll();
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    Future.delayed(const Duration(seconds: 5), () {
      if (_bannerController.hasClients && mounted) {
        final nextPage = _currentBanner + 1;
        final itemCount = _getFeaturedMovies().length;
        if (nextPage >= itemCount) {
          _bannerController.animateToPage(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else {
          _bannerController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
        _startAutoScroll();
      }
    });
  }

  Future<void> _loadMovies() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    await movieProvider.initializeData();
  }

  List<Movie> _getFeaturedMovies() {
    final movieProvider = Provider.of<MovieProvider>(context);
    return movieProvider.trendingMovies.take(5).toList();
  }

  Widget _buildHeroBanner() {
    final movieProvider = Provider.of<MovieProvider>(context);
    final featuredMovies = _getFeaturedMovies();

    if (movieProvider.isLoading) {
      return _buildBannerShimmer();
    }

    if (featuredMovies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 500,
          child: PageView.builder(
            controller: _bannerController,
            onPageChanged: (index) {
              setState(() {
                _currentBanner = index;
              });
            },
            itemCount: featuredMovies.length,
            itemBuilder: (context, index) {
              final movie = featuredMovies[index];
              return _buildBannerItem(movie);
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            featuredMovies.length,
                (index) {
              return Container(
                width: 8.0,
                height: 8.0,
                margin: const EdgeInsets.symmetric(horizontal: 4.0),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentBanner == index
                      ? AppTheme.accentRed
                      : Colors.white54,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildBannerItem(Movie movie) {
    return Stack(
      children: [
        // Background Image
        movie.hasBackdrop
            ? CachedNetworkImage(
          imageUrl: movie.backdropUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          placeholder: (context, url) => Container(
            color: AppTheme.surfaceBackground,
          ),
          errorWidget: (context, url, error) => Container(
            color: AppTheme.surfaceBackground,
            child: const Icon(
              Icons.movie_outlined,
              color: AppTheme.primaryYellow,
              size: 60,
            ),
          ),
        )
            : Container(
          color: AppTheme.surfaceBackground,
          child: const Icon(
            Icons.movie_outlined,
            color: AppTheme.primaryYellow,
            size: 60,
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
                Colors.black.withOpacity(0.7),
                Colors.black.withOpacity(0.9),
              ],
            ),
          ),
        ),

        // Content
        Positioned(
          left: 20,
          bottom: 60,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                movie.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryYellow,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      movie.ratingText,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    movie.year,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 300,
                child: Text(
                  movie.overview.isNotEmpty ? movie.overview : 'No overview available.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/movie-detail',
                        arguments: movie.id,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.play_arrow, size: 20),
                    label: const Text(
                      'Play',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/movie-detail',
                        arguments: movie.id,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    icon: const Icon(Icons.info_outline, size: 20),
                    label: const Text(
                      'More Info',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBannerShimmer() {
    return SizedBox(
      height: 500,
      child: Container(
        color: AppTheme.surfaceBackground,
        child: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.accentRed,
          ),
        ),
      ),
    );
  }

  Widget _buildMovieSection(String title, List<Movie> movies) {
    final movieProvider = Provider.of<MovieProvider>(context);

    if (movieProvider.isLoading) {
      return SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (context, index) => MovieCard.shimmer(),
        ),
      );
    }

    if (movies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          onSeeAll: () {},
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return MovieCard(
                movie: movie,
                onTap: () {
                  Navigator.of(context).pushNamed(
                    '/movie-detail',
                    arguments: movie.id,
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildErrorWidget() {
    final movieProvider = Provider.of<MovieProvider>(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.accentRed,
          ),
          const SizedBox(height: 16),
          Text(
            movieProvider.error ?? 'An error occurred',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadMovies,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentRed,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movieProvider = Provider.of<MovieProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accentRed, AppTheme.primaryYellow],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'FILM',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'TRAIL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 28),
            onPressed: () {
              Navigator.of(context).pushNamed('/search');
            },
          ),
          // FAVORITES ICON
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.isAuthenticated) {
                return IconButton(
                  icon: const Icon(Icons.favorite, size: 26),
                  onPressed: () {
                    Navigator.of(context).pushNamed('/favorites');
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              return IconButton(
                icon: const Icon(Icons.logout, size: 26),
                onPressed: () {
                  authProvider.logout();
                  Navigator.of(context).pushReplacementNamed('/login');
                },
              );
            },
          ),
        ],
      ),
      body: movieProvider.hasError && movieProvider.trendingMovies.isEmpty
          ? _buildErrorWidget()
          : RefreshIndicator(
        onRefresh: _loadMovies,
        color: AppTheme.accentRed,
        child: ListView(
          children: [
            _buildHeroBanner(),
            _buildMovieSection('Trending Now', movieProvider.trendingMovies),
            _buildMovieSection('Popular Movies', movieProvider.popularMovies),
            _buildMovieSection('Top Rated', movieProvider.topRatedMovies),
            _buildMovieSection('Coming Soon', movieProvider.upcomingMovies),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}