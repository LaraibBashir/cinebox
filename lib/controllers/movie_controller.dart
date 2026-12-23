import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';
import '../services/movie_service.dart';
import '../widgets/custom_snackbar.dart';

// Home, Search, Movie Detail and Reviews.
class MovieController extends GetxController {
  final MovieService movieService = Get.find<MovieService>();

  // =====================================================
  // HOME
  // =====================================================
  List<GenreModel> genres = [];
  List<MovieModel> trending = [];
  List<MovieModel> popular = [];
  bool isLoading = false;
  String errorMessage = '';

  int bannerIndex = 0; // dot indicator of the trending banner

  // Genre chips: null = "All"
  int? selectedGenreId;
  bool showAllPopular = false; // "See all" -> limit 50 instead of 10
  bool popularLoading = false;
  String popularError = '';

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
  }

  Future<void> fetchHomeData() async {
    isLoading = true;
    errorMessage = '';
    update();

    try {
      genres = await movieService.getGenres();
      trending = await movieService.getTrending();
      popular = await movieService.getMovies(
        genreId: selectedGenreId,
        limit: showAllPopular ? 50 : 10,
      );
    } catch (e) {
      errorMessage = ApiService.errorMessage(e);
    }

    isLoading = false;
    update();
  }

  // Only reloads the "Popular" list when a genre chip is tapped
  Future<void> fetchPopular() async {
    popularLoading = true;
    popularError = '';
    update();

    try {
      popular = await movieService.getMovies(
        genreId: selectedGenreId,
        limit: showAllPopular ? 50 : 10,
      );
    } catch (e) {
      popularError = ApiService.errorMessage(e);
    }

    popularLoading = false;
    update();
  }

  void selectGenre(int? genreId) {
    selectedGenreId = genreId;
    fetchPopular();
  }

  void toggleSeeAllPopular() {
    showAllPopular = !showAllPopular;
    fetchPopular();
  }

  void changeBanner(int index) {
    bannerIndex = index;
    update();
  }

  // =====================================================
  // SEARCH
  // =====================================================
  final searchController = TextEditingController();
  List<MovieModel> searchResults = [];
  bool searchLoading = false;
  String searchError = '';
  bool hasSearched = false; // false = show "type something" message
  int totalResults = 0;
  String lastQuery = '';

  Future<void> searchMovies() async {
    final query = searchController.text.trim();
    if (query.isEmpty) {
      // The API returns 400 for an empty q, so we don't call it
      showMessage('Search', 'Please type a movie, actor or director.');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    lastQuery = query;
    hasSearched = true;
    searchLoading = true;
    searchError = '';
    update();

    try {
      final result = await movieService.searchMovies(query);
      searchResults = result.movies;
      totalResults = result.totalResults;
    } catch (e) {
      searchError = ApiService.errorMessage(e);
    }

    searchLoading = false;
    update();
  }

  void clearSearch() {
    searchController.clear();
    searchResults = [];
    hasSearched = false;
    searchError = '';
    totalResults = 0;
    update();
  }

  // =====================================================
  // MOVIE DETAIL + REVIEWS
  // =====================================================
  int currentMovieId = 0;
  MovieModel? movie;
  bool detailLoading = false;
  String detailError = '';

  List<ReviewModel> reviews = [];
  double averageRating = 0;
  int totalReviews = 0;
  bool reviewsLoading = false;
  String reviewsError = '';

  // Called when a movie card is tapped (from any screen)
  void openMovieDetail(int movieId) {
    currentMovieId = movieId;
    movie = null;
    reviews = [];
    showReviewForm = false;
    fetchMovieDetail();
    fetchReviews();
    Get.toNamed(AppRoutes.movieDetail);
  }

  Future<void> fetchMovieDetail() async {
    detailLoading = true;
    detailError = '';
    update();

    try {
      movie = await movieService.getMovieDetail(currentMovieId);
    } catch (e) {
      detailError = ApiService.errorMessage(e); // e.g. 404 "Movie not found"
    }

    detailLoading = false;
    update();
  }

  Future<void> fetchReviews() async {
    reviewsLoading = true;
    reviewsError = '';
    update();

    try {
      final result = await movieService.getReviews(currentMovieId);
      reviews = result.reviews;
      averageRating = result.averageRating;
      totalReviews = result.totalReviews;
    } catch (e) {
      reviewsError = ApiService.errorMessage(e);
    }

    reviewsLoading = false;
    update();
  }

  // ---------------- Write review (form inside the detail screen) ----------------
  bool showReviewForm = false; // "Write review" button opens/closes it
  final reviewFormKey = GlobalKey<FormState>();
  final commentController = TextEditingController();
  int selectedRating = 0; // 0 = nothing selected yet
  String reviewError = ''; // shown under the stars
  bool isSubmittingReview = false;

  void toggleReviewForm() {
    showReviewForm = !showReviewForm;
    selectedRating = 0;
    reviewError = '';
    commentController.clear();
    update();
  }

  void selectRating(int rating) {
    selectedRating = rating;
    reviewError = '';
    update();
  }

  String? validateComment(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 3) return 'Comment must be at least 3 characters';
    if (text.length > 500) return 'Comment must be at most 500 characters';
    return null;
  }

  Future<void> submitReview() async {
    // rating: whole number 1-5
    if (selectedRating < 1 || selectedRating > 5) {
      reviewError = 'Please select a rating from 1 to 5 stars';
      update();
      return;
    }
    // comment: 3-500 characters
    if (!reviewFormKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isSubmittingReview = true;
    reviewError = '';
    update();

    try {
      final message = await movieService.addReview(
        currentMovieId,
        selectedRating,
        commentController.text.trim(),
      );
      showReviewForm = false; // hide the form
      commentController.clear();
      showMessage('Thank you!', message);
      fetchReviews(); // reload reviews so the new one appears
    } catch (e) {
      reviewError = ApiService.errorMessage(e);
    }

    isSubmittingReview = false;
    update();
  }
}
