import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'constants/app_colors.dart';

void main() async {
  // Needed because we use "await" before runApp()
  WidgetsFlutterBinding.ensureInitialized();

  // Open the local storage box (where the token is saved).
  // It must be ready BEFORE any screen or service reads the token.
  await GetStorage.init();

  runApp(const CineBoxApp());
}

class CineBoxApp extends StatelessWidget {
  const CineBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'CineBox',
      debugShowCheckedModeBanner: false,

      // Services + AuthController are created here once for the whole app
      initialBinding: InitialBinding(),

      // Named routes
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,

      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        primaryColor: AppColors.primary,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.primaryDark,
          surface: AppColors.surface,
          error: AppColors.error,
        ),
        textSelectionTheme: const TextSelectionThemeData(
          cursorColor: AppColors.primary,
        ),
        useMaterial3: true,
      ),
    );
  }
}
