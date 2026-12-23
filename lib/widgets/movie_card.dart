import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/movie_model.dart';

// Poster image from the API with a loading and an error placeholder.
class MoviePoster extends StatelessWidget {
  final String url;
  final double width;
  final double height;
  final double radius;

  const MoviePoster({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: AppColors.card,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: width,
            height: height,
            color: AppColors.card,
            child: const Icon(Icons.movie, color: AppColors.textSecondary),
          );
        },
      ),
    );
  }
}

// "★ 7.6" badge. The Figma design uses 3 styles:
// - onPoster: dark see-through badge on top of a poster (white text)
// - filled:   amber gradient badge (movie detail)
// - default:  light amber badge inside list cards (amber text)
class RatingBadge extends StatelessWidget {
  final double rating;
  final bool onPoster;
  final bool filled;

  const RatingBadge({
    super.key,
    required this.rating,
    this.onPoster = false,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor = AppColors.primary;
    Color starColor = AppColors.star;
    if (onPoster) textColor = Colors.white;
    if (filled) {
      textColor = AppColors.textDark;
      starColor = AppColors.textDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        gradient: filled ? AppColors.primaryGradient : null,
        color: filled
            ? null
            : onPoster
                ? Colors.black.withOpacity(0.6)
                : AppColors.primary.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 13, color: starColor),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// Vertical card: poster + rating badge + title + "2024 · Adventure"
// Used in "Trending now" (Home) and in the Search grid.
class MovieCard extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;
  final double width;
  final double posterHeight;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
    this.width = 130,
    this.posterHeight = 180,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                MoviePoster(
                  url: movie.posterUrl,
                  width: width,
                  height: posterHeight,
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: RatingBadge(rating: movie.rating, onPoster: true),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              movie.yearAndGenre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Horizontal row: small poster + title + genres + rating/runtime/year
// Used in "Popular" (Home) and on the Watchlist screen.
// "trailing" = the button on the right (bookmark or delete).
class MovieListTile extends StatelessWidget {
  final MovieModel movie;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? bottomText;

  const MovieListTile({
    super.key,
    required this.movie,
    required this.onTap,
    this.trailing,
    this.bottomText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            MoviePoster(
              url: movie.posterUrl,
              width: 66,
              height: 88,
              radius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    movie.genreText,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingBadge(rating: movie.rating),
                      const SizedBox(width: 8),
                      if (movie.runtime > 0) ...[
                        const Icon(Icons.access_time,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          '${movie.runtimeText} · ${movie.year}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (bottomText != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      bottomText!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
