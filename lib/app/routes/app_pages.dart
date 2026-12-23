import 'package:get/get.dart';

import '../../controllers/main_controller.dart';
import '../../controllers/movie_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/watchlist_controller.dart';
import '../../views/auth/login_screen.dart';
import '../../views/auth/register_screen.dart';
import '../../views/main/main_screen.dart';
import '../../views/movies/movie_detail_screen.dart';
import '../../views/splash/splash_screen.dart';
import 'app_routes.dart';

// Connects every route name to its screen (and its binding).
class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainScreen(),
      // Binding = dependency injection for this route.
      // These controllers are created when we open the main screen
      // and deleted automatically when we logout (Get.offAllNamed).
      binding: BindingsBuilder(() {
        Get.put(MainController());
        Get.put(MovieController());
        Get.put(WatchlistController());
        Get.put(ProfileController());
      }),
    ),
    GetPage(
      name: AppRoutes.movieDetail,
      // Uses MovieController + WatchlistController that already exist
      page: () => const MovieDetailScreen(),
    ),
  ];
}
