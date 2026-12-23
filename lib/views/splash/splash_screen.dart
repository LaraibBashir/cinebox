import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_assets.dart';
import '../../constants/app_colors.dart';
import '../../controllers/auth_controller.dart';

// Shows the logo + a loader while AuthController.checkAuth() decides
// where to go (Login or Home). If the server can't be reached,
// it shows the error and a Retry button.
class SplashScreen extends GetView<AuthController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<AuthController>(
        // initState runs once when the screen opens.
        // We wait 1 second so the logo is visible, then check the token.
        initState: (_) {
          Future.delayed(const Duration(seconds: 1), controller.checkAuth);
        },
        builder: (controller) {
          return Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.3),
                radius: 1.0,
                colors: [Color(0xFF3A2410), AppColors.background],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(AppAssets.logo, width: 96, height: 96),
                const SizedBox(height: 16),
                const Text(
                  'CineBox',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your movies, your watchlist',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 40),
                if (controller.splashError.isEmpty)
                  const CircularProgressIndicator(color: AppColors.primary)
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        Text(
                          controller.splashError,
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: controller.checkAuth,
                          icon: const Icon(Icons.refresh,
                              color: AppColors.primary),
                          label: const Text('Retry',
                              style: TextStyle(color: AppColors.primary)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
