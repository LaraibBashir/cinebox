import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/movie_service.dart';

// Runs once when the app starts (see initialBinding in main.dart).
// permanent: true = GetX never deletes these objects.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Order matters: services use Get.find<ApiService>()
    Get.put(ApiService(), permanent: true);
    Get.put(AuthService(), permanent: true);
    Get.put(MovieService(), permanent: true);

    Get.put(AuthController(), permanent: true);
  }
}
