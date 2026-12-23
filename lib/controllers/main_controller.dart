import 'package:get/get.dart';

import 'profile_controller.dart';

// Remembers which bottom-bar tab is selected.
// 0 = Home, 1 = Search, 2 = Watchlist, 3 = Profile
class MainController extends GetxController {
  int currentIndex = 0;

  void changeTab(int index) {
    currentIndex = index;
    update();

    // Profile stats (watchlist / reviews count) may have changed,
    // so load the profile again every time the tab is opened.
    if (index == 3) {
      Get.find<ProfileController>().fetchProfile();
    }
  }
}
