import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/movie_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../models/movie_model.dart';
import '../../models/review_model.dart';
import '../../widgets/api_state_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/movie_card.dart';

// Opened with controller.openMovieDetail(id), which also starts
// loading GET /movies/{id} and GET /movies/{id}/reviews.
class MovieDetailScreen extends GetView<MovieController> {
  const MovieDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MovieController>(
      builder: (controller) {
        final movie = controller.movie;

        return Scaffold(
          body: movie == null
              // Loading / error state (with a back button on top)
              ? Stack(
                  children: [
                    ApiStateWidget(
                      isLoading: controller.detailLoading,
                      errorMessage: controller.detailError,
                      onRetry: controller.fetchMovieDetail,
                      isEmpty: true,
                      emptyMessage: 'Movie not found.',
                      child: const SizedBox(),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: CustomIconButton(
                          icon: Icons.arrow_back_ios_new,
                          onPressed: () => Get.back(),
                        ),
                      ),
                    ),
                  ],
                )
              : _content(movie),
          // Fixed button at the bottom (only when the movie is loaded)
          bottomNavigationBar: movie == null ? null : _watchlistButton(movie),
        );
      },
    );
  }

  Widget _content(MovieModel movie) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _backdropAndPoster(movie),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _infoChips(movie),
                const SizedBox(height: 12),
                _genresAndDirector(movie),
                const SizedBox(height: 22),
                _title('Storyline'),
                const SizedBox(height: 8),
                Text(
                  movie.overview.isEmpty
                      ? 'No storyline available.'
                      : movie.overview,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (movie.cast.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _title('Cast'),
                  const SizedBox(height: 12),
                  _castList(movie),
                ],
                const SizedBox(height: 22),
                _reviewsSection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Top part ----------------
  Widget _backdropAndPoster(MovieModel movie) {
    return SizedBox(
      height: 360,
      child: Stack(
        children: [
          // Backdrop image
          SizedBox(
            height: 260,
            width: double.infinity,
            child: Image.network(
              movie.backdropUrl,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(color: AppColors.card),
            ),
          ),
          // Fade the backdrop into the background color
          Container(
            height: 262,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppColors.background],
              ),
            ),
          ),
          // Back + bookmark buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomIconButton(
                    icon: Icons.arrow_back_ios_new,
                    onPressed: () => Get.back(),
                  ),
                  GetBuilder<WatchlistController>(
                    builder: (watchlist) {
                      final saved = watchlist.isInWatchlist(movie.id);
                      return CustomIconButton(
                        icon: saved ? Icons.bookmark : Icons.bookmark_border,
                        iconColor:
                            saved ? AppColors.primary : AppColors.textPrimary,
                        onPressed: () => watchlist.toggleWatchlist(movie.id),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Poster + title
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoviePoster(url: movie.posterUrl, width: 110, height: 160),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        movie.title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (movie.tagline.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          movie.tagline,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          RatingBadge(rating: movie.rating, filled: true),
                          const SizedBox(width: 8),
                          Text(
                            '${movie.voteCount} votes',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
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
        ],
      ),
    );
  }

  // "2h 21m" | "2025" | "English"
  Widget _infoChips(MovieModel movie) {
    return Row(
      children: [
        if (movie.runtime > 0) ...[
          Expanded(child: _infoChip(Icons.access_time, movie.runtimeText)),
          const SizedBox(width: 8),
        ],
        Expanded(child: _infoChip(Icons.calendar_today, '${movie.year}')),
        if (movie.language.isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(child: _infoChip(Icons.language, movie.language)),
        ],
      ],
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _genresAndDirector(MovieModel movie) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...movie.genres.map(
          (genre) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              genre.name,
              style: const TextStyle(color: AppColors.primary, fontSize: 12),
            ),
          ),
        ),
        if (movie.director != null)
          Text(
            'Directed by ${movie.director!.name}',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
      ],
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  // ---------------- Cast ----------------
  Widget _castList(MovieModel movie) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: movie.cast.length,
        separatorBuilder: (c, i) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final person = movie.cast[index];
          return SizedBox(
            width: 64,
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      person.profileUrl,
                      fit: BoxFit.cover,
                      // If there is no photo, show the initials
                      errorBuilder: (c, e, s) => Container(
                        color: AppColors.card,
                        alignment: Alignment.center,
                        child: Text(
                          person.initials,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 11),
                ),
                Text(
                  person.character,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 10),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- Reviews ----------------
  Widget _reviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _title('Reviews'),
            OutlinedButton.icon(
              onPressed: controller.toggleReviewForm,
              icon: Icon(
                controller.showReviewForm ? Icons.close : Icons.add,
                size: 16,
                color: AppColors.primary,
              ),
              label: Text(
                controller.showReviewForm ? 'Cancel' : 'Write review',
                style: const TextStyle(color: AppColors.primary, fontSize: 12),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (controller.showReviewForm) ...[
          _reviewForm(),
          const SizedBox(height: 16),
        ],
        ApiStateWidget(
          isLoading: controller.reviewsLoading,
          errorMessage: controller.reviewsError,
          onRetry: controller.fetchReviews,
          isEmpty: controller.reviews.isEmpty,
          emptyMessage: 'No reviews yet. Be the first to write one!',
          emptyIcon: Icons.rate_review_outlined,
          child: Column(
            children: [
              _averageBox(),
              const SizedBox(height: 12),
              ...controller.reviews.map((review) => _reviewCard(review)),
            ],
          ),
        ),
      ],
    );
  }

  // "4.0 ★★★★☆  Based on 2 reviews"
  Widget _averageBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            controller.averageRating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _stars(controller.averageRating.round(), 18),
              const SizedBox(height: 4),
              Text(
                'Based on ${controller.totalReviews} reviews',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reviewCard(ReviewModel review) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        // My own review gets an amber border (isMine from the API)
        border: review.isMine ? Border.all(color: AppColors.primary) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withOpacity(0.2),
                child: Text(
                  review.initials,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.isMine ? '${review.userName} (You)' : review.userName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      review.dateText,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              _stars(review.rating, 14),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.comment,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _stars(int rating, double size) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star_rounded : Icons.star_outline_rounded,
          color: AppColors.star,
          size: size,
        );
      }),
    );
  }

  // Form: tap stars (1-5) + comment (3-500 chars)
  Widget _reviewForm() {
    return Form(
      key: controller.reviewFormKey,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your rating',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(5, (index) {
                final int star = index + 1;
                return GestureDetector(
                  onTap: () => controller.selectRating(star),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Icon(
                      star <= controller.selectedRating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.star,
                      size: 34,
                    ),
                  ),
                );
              }),
            ),
            if (controller.reviewError.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                controller.reviewError,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 12),
            CustomTextField(
              hint: 'What did you think of the movie?',
              controller: controller.commentController,
              maxLines: 3,
              validator: controller.validateComment,
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Submit review',
              isLoading: controller.isSubmittingReview,
              onPressed: controller.submitReview,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Bottom button ----------------
  Widget _watchlistButton(MovieModel movie) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: GetBuilder<WatchlistController>(
          builder: (watchlist) {
            final bool saved = watchlist.isInWatchlist(movie.id);
            return CustomButton(
              text: saved ? 'Remove from Watchlist' : 'Add to Watchlist',
              icon: saved ? Icons.bookmark_remove : Icons.bookmark_add,
              isLoading: watchlist.busyMovieId == movie.id,
              onPressed: () => watchlist.toggleWatchlist(movie.id),
            );
          },
        ),
      ),
    );
  }
}
