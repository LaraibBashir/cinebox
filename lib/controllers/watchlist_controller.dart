import 'package:get/get.dart';

import '../services/api_service.dart';
import '../services/movie_service.dart';
import '../models/movie_model.dart';
import '../widgets/custom_snackbar.dart';

// GET / POST / DELETE watchlist
class WatchlistController extends GetxController {
  final MovieService movieService = Get.find<MovieService>();

  List<MovieModel> watchlist = [];
  bool isLoading = false;
  String errorMessage = '';

  // id of the movie being added/removed (shows a small spinner on it)
  int busyMovieId = 0;

  @override
  void onInit() {
    super.onInit();
    fetchWatchlist();
  }

  Future<void> fetchWatchlist() async {
    isLoading = true;
    errorMessage = '';
    update();

    try {
      watchlist = await movieService.getWatchlist();
    } catch (e) {
      errorMessage = ApiService.errorMessage(e);
    }

    isLoading = false;
    update();
  }

  // Used by bookmark icons on Home and the button on Movie Detail
  bool isInWatchlist(int movieId) {
    return watchlist.any((movie) => movie.id == movieId);
  }

  Future<void> addToWatchlist(int movieId) async {
    busyMovieId = movieId;
    update();

    try {
      final message = await movieService.addToWatchlist(movieId);
      showMessage('Watchlist', message);
      await fetchWatchlist(); // get the new list (with addedAt)
    } catch (e) {
      // 409 already added, 404 movie not found
      showMessage('Watchlist', ApiService.errorMessage(e), isError: true);
    }

    busyMovieId = 0;
    update();
  }

  Future<void> removeFromWatchlist(int movieId) async {
    busyMovieId = movieId;
    update();

    try {
      final message = await movieService.removeFromWatchlist(movieId);
      // Remove it from our list directly, no need to reload everything
      watchlist.removeWhere((movie) => movie.id == movieId);
      showMessage('Watchlist', message);
    } catch (e) {
      // 404 not in watchlist
      showMessage('Watchlist', ApiService.errorMessage(e), isError: true);
    }

    busyMovieId = 0;
    update();
  }

  void toggleWatchlist(int movieId) {
    if (busyMovieId != 0) return; // wait for the previous request
    if (isInWatchlist(movieId)) {
      removeFromWatchlist(movieId);
    } else {
      addToWatchlist(movieId);
    }
  }
}
