import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../constants/app_assets.dart';
import '../../constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/movie_card.dart';

class LoginScreen extends GetView<AuthController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // GetBuilder rebuilds when controller.update() is called
      // (posters loaded, loading state, show/hide password)
      body: GetBuilder<AuthController>(
        // Load the posters for the collage once when the screen opens
        initState: (_) => controller.fetchLoginPosters(),
        builder: (controller) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _posterCollage(context),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Form(
                    key: controller.loginFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo + app name
                        Row(
                          children: [
                            Image.asset(AppAssets.logo, width: 34, height: 34),
                            const SizedBox(width: 10),
                            const Text(
                              'CineBox',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Welcome back',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Log in to continue your movie journey.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        CustomTextField(
                          label: 'Email',
                          hint: 'demo@cinebox.com',
                          controller: controller.loginEmailController,
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: controller.validateEmail,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Password',
                          hint: 'Your password',
                          controller: controller.loginPasswordController,
                          prefixIcon: Icons.lock_outline,
                          obscureText: controller.hideLoginPassword,
                          validator: controller.validatePassword,
                          onSubmitted: (_) => controller.login(),
                          suffixIcon: IconButton(
                            onPressed: controller.toggleLoginPassword,
                            icon: Icon(
                              controller.hideLoginPassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        CustomButton(
                          text: 'Log in',
                          isLoading: controller.isLoading,
                          onPressed: controller.login,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                            GestureDetector(
                              onTap: () => Get.toNamed(AppRoutes.register),
                              child: const Text(
                                'Sign up',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Tilted grid of 6 posters (3 columns x 2) that fades into the background,
  // like the top of the Figma login screen.
  Widget _posterCollage(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double posterWidth = screenWidth * 0.3;
    final double posterHeight = posterWidth * 1.45;

    // Poster number "index" (or an empty dark card if not loaded yet)
    Widget poster(int index) {
      if (index < controller.loginPosters.length) {
        return MoviePoster(
          url: controller.loginPosters[index],
          width: posterWidth,
          height: posterHeight,
          radius: 16,
        );
      }
      return Container(
        width: posterWidth,
        height: posterHeight,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
      );
    }

    Widget column(int first, double moveDown) {
      return Transform.translate(
        offset: Offset(0, moveDown),
        child: Column(
          children: [
            poster(first),
            const SizedBox(height: 12),
            poster(first + 1),
          ],
        ),
      );
    }

    return SizedBox(
      height: 340,
      width: double.infinity,
      child: Stack(
        children: [
          // ClipRect + OverflowBox: the rotated grid is bigger than the
          // screen, so we let it overflow and cut off the extra part.
          Positioned.fill(
            child: ClipRect(
              child: OverflowBox(
                maxWidth: screenWidth * 1.3,
                maxHeight: 600,
                child: Transform.rotate(
                  angle: -0.17, // about -10 degrees
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      column(0, -20),
                      const SizedBox(width: 12),
                      column(2, 30),
                      const SizedBox(width: 12),
                      column(4, -10),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Fade the posters into the dark background at the bottom
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.background.withOpacity(0.1),
                    AppColors.background.withOpacity(0.4),
                    AppColors.background,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
