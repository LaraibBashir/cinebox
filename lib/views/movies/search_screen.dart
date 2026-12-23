import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/movie_controller.dart';
import '../../widgets/api_state_widget.dart';
import '../../widgets/movie_card.dart';

class SearchScreen extends GetView<MovieController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MovieController>(
      builder: (controller) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Find movies by title, actor or director',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              _searchField(),
              const SizedBox(height: 14),
              if (controller.hasSearched &&
                  !controller.searchLoading &&
                  controller.searchError.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${controller.totalResults} results for "${controller.lastQuery}"',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              Expanded(child: _results()),
            ],
          ),
        );
      },
    );
  }

  Widget _searchField() {
    return TextField(
      controller: controller.searchController,
      textInputAction: TextInputAction.search,
      // Search when the user presses the keyboard search button
      onSubmitted: (_) => controller.searchMovies(),
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search movies, actors, directors',
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: const Icon(Icons.search, color: AppColors.primary),
        suffixIcon: IconButton(
          onPressed: controller.clearSearch,
          icon: const Icon(Icons.close, color: AppColors.textSecondary),
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _results() {
    // Before the first search: just a hint
    if (!controller.hasSearched) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.manage_search, color: AppColors.textSecondary, size: 52),
            SizedBox(height: 12),
            Text(
              'Type a title, actor or director\nand press search.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ApiStateWidget(
      isLoading: controller.searchLoading,
      errorMessage: controller.searchError,
      onRetry: controller.searchMovies,
      isEmpty: controller.searchResults.isEmpty,
      emptyMessage: 'No movies found for "${controller.lastQuery}".',
      emptyIcon: Icons.search_off,
      child: GridView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: controller.searchResults.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: 0.5,
        ),
        itemBuilder: (context, index) {
          final movie = controller.searchResults[index];
          // LayoutBuilder gives us the width of one grid cell,
          // so the card fits on every screen size
          return LayoutBuilder(
            builder: (context, constraints) {
              return MovieCard(
                movie: movie,
                width: constraints.maxWidth,
                posterHeight: constraints.maxWidth * 1.45,
                onTap: () => controller.openMovieDetail(movie.id),
              );
            },
          );
        },
      ),
    );
  }
}
