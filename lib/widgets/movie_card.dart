import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';

class MovieCard extends StatelessWidget {
  final Movie? movie;
  final VoidCallback? onTap;

  const MovieCard({
    super.key,
    this.movie,
    this.onTap,
  });

  factory MovieCard.shimmer() {
    return const MovieCard(movie: null);
  }

  @override
  Widget build(BuildContext context) {
    final isShimmer = movie == null;

    return GestureDetector(
      onTap: isShimmer ? null : onTap,
      child: Container(
        width: 120,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster Image
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: isShimmer
                          ? Container(
                        color: AppTheme.surfaceBackground,
                        child: const Center(
                          child: Icon(
                            Icons.movie_outlined,
                            color: AppTheme.primaryYellow,
                            size: 40,
                          ),
                        ),
                      )
                          : (movie!.hasPoster
                          ? CachedNetworkImage(
                        imageUrl: movie!.posterUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => Container(
                          color: AppTheme.surfaceBackground,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.accentRed,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.surfaceBackground,
                          child: const Center(
                            child: Icon(
                              Icons.movie_outlined,
                              color: AppTheme.primaryYellow,
                              size: 40,
                            ),
                          ),
                        ),
                      )
                          : Container(
                        color: AppTheme.surfaceBackground,
                        child: const Center(
                          child: Icon(
                            Icons.movie_outlined,
                            color: AppTheme.primaryYellow,
                            size: 40,
                          ),
                        ),
                      )),
                    ),
                  ),
                  if (!isShimmer && movie!.voteAverage > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppTheme.primaryYellow,
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              movie!.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Title
            isShimmer
                ? Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppTheme.surfaceBackground,
                borderRadius: BorderRadius.circular(4),
              ),
            )
                : Text(
              movie!.title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // Year
            isShimmer
                ? Container(
              height: 10,
              width: 40,
              decoration: BoxDecoration(
                color: AppTheme.surfaceBackground,
                borderRadius: BorderRadius.circular(4),
              ),
            )
                : Text(
              movie!.year,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}