import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/main_controller.dart';
import '../../controllers/movie_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/movie_model.dart';
import '../../widgets/api_state_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/movie_card.dart';

class HomeScreen extends GetView<MovieController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MovieController>(
      builder: (controller) {
        return ApiStateWidget(
          isLoading: controller.isLoading,
          errorMessage: controller.errorMessage,
          onRetry: controller.fetchHomeData,
          isEmpty: controller.trending.isEmpty && controller.popular.isEmpty,
          emptyMessage: 'No movies found.',
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: controller.fetchHomeData,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              children: [
                const _Header(),
                const SizedBox(height: 18),
                _searchBar(),
                const SizedBox(height: 20),
                if (controller.trending.isNotEmpty) _trendingBanner(),
                const SizedBox(height: 20),
                _genreChips(),
                const SizedBox(height: 22),
                _sectionHeader('Trending now'),
                const SizedBox(height: 12),
                _trendingList(),
                const SizedBox(height: 22),
                _sectionHeader(
                  'Popular',
                  actionText: controller.showAllPopular ? 'Show less' : 'See all',
                  onAction: controller.toggleSeeAllPopular,
                ),
                const SizedBox(height: 12),
                _popularList(),
              ],
            ),
          ),
        );
      },
    );
  }

  // Tapping the search bar opens the Search tab
  Widget _searchBar() {
    return GestureDetector(
      onTap: () => Get.find<MainController>().changeTab(1),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: AppColors.textSecondary, size: 20),
            SizedBox(width: 10),
            Text(
              'Search movies, actors, directors',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  // Big banner (PageView) with the trending movies + dots
  Widget _trendingBanner() {
    final banners = controller.trending.take(5).toList();

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            itemCount: banners.length,
            onPageChanged: controller.changeBanner,
            itemBuilder: (context, index) {
              return _bannerItem(banners[index], index + 1);
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (index) {
            final bool active = controller.bannerIndex == index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.border,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _bannerItem(MovieModel movie, int position) {
    return GestureDetector(
      onTap: () => controller.openMovieDetail(movie.id),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // backdrop image from the API
              Image.network(
                movie.backdropUrl,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                  ),
                ),
              ),
              // dark gradient so the white text is readable
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.75),
                      Colors.transparent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '#$position TRENDING',
                              style: const TextStyle(
                                color: AppColors.textDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            movie.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: AppColors.star, size: 16),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${movie.rating}  ·  ${movie.genres.isNotEmpty ? movie.genres.first.name : ''}  ·  ${movie.year}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.35),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.25)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'View details',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Icon(Icons.chevron_right,
                                    color: Colors.white, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Poster slightly tilted, like the Figma banner
                    Transform.rotate(
                      angle: 0.12,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: MoviePoster(
                            url: movie.posterUrl, width: 82, height: 118),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // "All", "Action", "Comedy"... from GET /genres
  Widget _genreChips() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _chip('All', null),
          ...controller.genres.map((genre) => _chip(genre.name, genre.id)),
        ],
      ),
    );
  }

  Widget _chip(String name, int? genreId) {
    final bool selected = controller.selectedGenreId == genreId;

    return GestureDetector(
      onTap: () => controller.selectGenre(genreId),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: selected ? AppColors.textDark : AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // "Popular            See all >"
  Widget _sectionHeader(String title,
      {String? actionText, VoidCallback? onAction}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (actionText != null)
          GestureDetector(
            onTap: onAction,
            child: Row(
              children: [
                Text(
                  actionText,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Icon(Icons.chevron_right,
                    color: AppColors.primary, size: 18),
              ],
            ),
          ),
      ],
    );
  }

  // Horizontal list of MovieCard
  Widget _trendingList() {
    return SizedBox(
      height: 215,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.trending.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final movie = controller.trending[index];
          return MovieCard(
            movie: movie,
            width: 120,
            posterHeight: 165,
            onTap: () => controller.openMovieDetail(movie.id),
          );
        },
      ),
    );
  }

  // Popular list (changes with the selected genre chip).
  // It has its own loading / error / empty state.
  Widget _popularList() {
    return ApiStateWidget(
      isLoading: controller.popularLoading,
      errorMessage: controller.popularError,
      onRetry: controller.fetchPopular,
      isEmpty: controller.popular.isEmpty,
      emptyMessage: 'No movies in this genre yet.',
      // GetBuilder for the watchlist so bookmark icons update
      child: GetBuilder<WatchlistController>(
        builder: (watchlistController) {
          return Column(
            children: controller.popular.map((movie) {
              final bool saved = watchlistController.isInWatchlist(movie.id);
              final bool busy = watchlistController.busyMovieId == movie.id;

              return MovieListTile(
                movie: movie,
                onTap: () => controller.openMovieDetail(movie.id),
                trailing: busy
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.primary),
                        ),
                      )
                    : SquareIconButton(
                        icon: saved ? Icons.bookmark : Icons.bookmark_border,
                        color: saved
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        onPressed: () =>
                            watchlistController.toggleWatchlist(movie.id),
                      ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

// Avatar with initials + greeting + user name
class _Header extends StatelessWidget {
  const _Header();

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (auth) {
        final user = auth.user;
        return Row(
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: CircleAvatar(
                backgroundColor: AppColors.surface,
                child: Text(
                  user?.initials ?? '?',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    user?.name ?? '',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            // Bell from the design. The API has no notifications
            // endpoint, so this button is only for the look.
            const SquareIconButton(
              icon: Icons.notifications_none,
              color: AppColors.textPrimary,
              onPressed: null,
            ),
          ],
        );
      },
    );
  }
}
