import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../theme/app_theme.dart';

class HeroBanner extends StatelessWidget {
  final Movie? movie;
  final VoidCallback onTap;

  const HeroBanner({
    super.key,
    this.movie,
    required this.onTap,
  });

  factory HeroBanner.shimmer() {
    return HeroBanner(movie: null, onTap: () {});
  }

  @override
  Widget build(BuildContext context) {
    final isShimmer = movie == null;

    return GestureDetector(
      onTap: isShimmer ? null : onTap,
      child: Container(
        height: 500,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(0),
        ),
        child: Stack(
          children: [
            // Background Image or Shimmer
            if (isShimmer)
              Container(
                color: AppTheme.surfaceBackground,
                child: const Center(
                  child: Icon(
                    Icons.movie_outlined,
                    color: AppTheme.primaryYellow,
                    size: 60,
                  ),
                ),
              )
            else
              Image.network(
                movie!.backdropUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppTheme.surfaceBackground,
                  child: const Icon(
                    Icons.movie_outlined,
                    color: AppTheme.primaryYellow,
                    size: 60,
                  ),
                ),
              ),

            // Gradient Overlay
            if (!isShimmer)
              ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Color(0xFF0F0F0F),
                    ],
                    stops: [0.0, 0.5, 1.0],
                  ).createShader(rect);
                },
                blendMode: BlendMode.darken,
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                ),
              ),

            // Content
            if (!isShimmer)
              Positioned(
                left: 20,
                bottom: 60,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie!.title,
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
                            movie!.ratingText,
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          movie!.releaseDate.split('-')[0],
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
                      width: 200,
                      child: Text(
                        movie!.overview,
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
                          onPressed: onTap,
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
                          onPressed: onTap,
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
        ),
      ),
    );
  }
}