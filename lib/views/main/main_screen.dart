import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/main_controller.dart';
import '../home/home_screen.dart';
import '../movies/search_screen.dart';
import '../profile/profile_screen.dart';
import '../watchlist/watchlist_screen.dart';

// Holds the 4 tabs + the custom bottom bar from the Figma design.
// IndexedStack keeps every tab alive, so data is not reloaded
// each time we switch tabs.
class MainScreen extends GetView<MainController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder: (controller) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: controller.currentIndex,
              children: const [
                HomeScreen(),
                SearchScreen(),
                WatchlistScreen(),
                ProfileScreen(),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(0, Icons.home_outlined, 'Home'),
                  _navItem(1, Icons.search, 'Search'),
                  _navItem(2, Icons.bookmark_border, 'Watchlist'),
                  _navItem(3, Icons.person_outline, 'Profile'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Selected tab = amber pill with icon + label, others = icon only
  Widget _navItem(int index, IconData icon, String label) {
    final bool selected = controller.currentIndex == index;

    return GestureDetector(
      onTap: () => controller.changeTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            if (selected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
