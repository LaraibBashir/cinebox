import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/movie_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../widgets/api_state_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/movie_card.dart';

class WatchlistScreen extends GetView<WatchlistController> {
  const WatchlistScreen({super.key});

  // "addedAt" from the API -> "Added just now" / "Added 2 days ago"
  String _addedText(String addedAt) {
    final date = DateTime.tryParse(addedAt);
    if (date == null) return '';
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.inMinutes < 1) return 'Added just now';
    if (diff.inHours < 1) return 'Added ${diff.inMinutes} min ago';
    if (diff.inDays < 1) return 'Added ${diff.inHours} hours ago';
    if (diff.inDays == 1) return 'Added yesterday';
    return 'Added ${diff.inDays} days ago';
  }

  @override
  Widget build(BuildContext context) {
    final movieController = Get.find<MovieController>();

    return GetBuilder<WatchlistController>(
      builder: (controller) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Watchlist',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Count badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.bookmark,
                            size: 14, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          '${controller.watchlist.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Movies you saved to watch later',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ApiStateWidget(
                  isLoading: controller.isLoading,
                  errorMessage: controller.errorMessage,
                  onRetry: controller.fetchWatchlist,
                  isEmpty: controller.watchlist.isEmpty,
                  emptyMessage:
                      'Your watchlist is empty.\nTap the bookmark on any movie to save it.',
                  emptyIcon: Icons.bookmark_border,
                  child: RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: controller.fetchWatchlist,
                    child: ListView.builder(
                      itemCount: controller.watchlist.length,
                      itemBuilder: (context, index) {
                        final movie = controller.watchlist[index];
                        final bool busy = controller.busyMovieId == movie.id;

                        return MovieListTile(
                          movie: movie,
                          bottomText: _addedText(movie.addedAt),
                          onTap: () =>
                              movieController.openMovieDetail(movie.id),
                          trailing: busy
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.error),
                                  ),
                                )
                              : SquareIconButton(
                                  // DELETE /watchlist/{movieId}
                                  icon: Icons.delete_outline,
                                  color: AppColors.error,
                                  onPressed: () =>
                                      controller.removeFromWatchlist(movie.id),
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
