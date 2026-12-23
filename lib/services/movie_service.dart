import 'package:get/get.dart';

import '../models/genre_model.dart';
import '../models/movie_model.dart';
import '../models/review_model.dart';
import 'api_service.dart';

// Holds the data of GET /movies/search (paged response)
class SearchResult {
  final List<MovieModel> movies;
  final int totalResults;

  SearchResult(this.movies, this.totalResults);
}

// Holds the data of GET /movies/{id}/reviews
class ReviewsResult {
  final double averageRating;
  final int totalReviews;
  final List<ReviewModel> reviews;

  ReviewsResult(this.averageRating, this.totalReviews, this.reviews);
}

// Movies, Reviews and Watchlist API calls
class MovieService {
  final ApiService api = Get.find<ApiService>();

  // ---------------- Movies ----------------

  // GET /genres -> data: [ {id, name} ]
  Future<List<GenreModel>> getGenres() async {
    final response = await api.get('/genres');
    final List data = response['data'];
    return data.map((g) => GenreModel.fromJson(g)).toList();
  }

  // GET /movies/trending -> data: [ movie, movie, ... ] (not paged)
  Future<List<MovieModel>> getTrending() async {
    final response = await api.get('/movies/trending');
    final List data = response['data'];
    return data.map((m) => MovieModel.fromJson(m)).toList();
  }

  // GET /movies?page=1&limit=10&sort=popular(&genre=1)
  // -> data: { page, limit, totalPages, totalResults, results: [...] }
  // limit can be up to 50 (used by "See all")
  Future<List<MovieModel>> getMovies({int? genreId, int limit = 10}) async {
    String url = '/movies?page=1&limit=$limit&sort=popular';
    if (genreId != null) {
      url += '&genre=$genreId';
    }
    final response = await api.get(url);
    final List results = response['data']['results'];
    return results.map((m) => MovieModel.fromJson(m)).toList();
  }

  // GET /movies/search?q=the&page=1 -> same paged shape as /movies
  Future<SearchResult> searchMovies(String query) async {
    final q = Uri.encodeQueryComponent(query);
    final response = await api.get('/movies/search?q=$q&page=1');
    final data = response['data'];
    final List results = data['results'];
    return SearchResult(
      results.map((m) => MovieModel.fromJson(m)).toList(),
      data['totalResults'] ?? results.length,
    );
  }

  // GET /movies/{id} -> full movie detail
  Future<MovieModel> getMovieDetail(int id) async {
    final response = await api.get('/movies/$id');
    return MovieModel.fromJson(response['data']);
  }

  // ---------------- Reviews ----------------

  // GET /movies/{id}/reviews
  // -> data: { movieId, averageRating, totalReviews, reviews: [...] }
  Future<ReviewsResult> getReviews(int movieId) async {
    final response = await api.get('/movies/$movieId/reviews');
    final data = response['data'];
    final List list = data['reviews'] ?? [];
    return ReviewsResult(
      (data['averageRating'] ?? 0).toDouble(),
      data['totalReviews'] ?? list.length,
      list.map((r) => ReviewModel.fromJson(r)).toList(),
    );
  }

  // POST /movies/{id}/reviews  body: { rating, comment } -> 201
  Future<String> addReview(int movieId, int rating, String comment) async {
    final response = await api.post('/movies/$movieId/reviews', {
      'rating': rating,
      'comment': comment,
    });
    return response['message'] ?? 'Review added';
  }

  // ---------------- Watchlist ----------------

  // GET /watchlist -> data: [ movie + addedAt, ... ] newest first
  Future<List<MovieModel>> getWatchlist() async {
    final response = await api.get('/watchlist');
    final List data = response['data'];
    return data.map((m) => MovieModel.fromJson(m)).toList();
  }

  // POST /watchlist  body: { "movieId": 8 } -> 201
  Future<String> addToWatchlist(int movieId) async {
    final response = await api.post('/watchlist', {'movieId': movieId});
    return response['message'] ?? 'Added to watchlist';
  }

  // DELETE /watchlist/{movieId}
  Future<String> removeFromWatchlist(int movieId) async {
    final response = await api.delete('/watchlist/$movieId');
    return response['message'] ?? 'Removed from watchlist';
  }
}
