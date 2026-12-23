import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/routes/app_routes.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/movie_service.dart';
import '../widgets/custom_snackbar.dart';

// Splash check, Login, Register and Logout.
// Created once in InitialBinding (permanent).
class AuthController extends GetxController {
  final AuthService authService = Get.find<AuthService>();

  // The logged-in user (shown on Home: "Good evening, Ali Khan")
  UserModel? user;

  // Used by Login and Register buttons
  bool isLoading = false;

  // ---------------- Splash ----------------
  String splashError = '';

  // ---------------- Login poster collage ----------------
  // The Figma login screen shows movie posters at the top.
  // We take them from GET /movies/trending (public, no token needed).
  List<String> loginPosters = [];

  Future<void> fetchLoginPosters() async {
    if (loginPosters.isNotEmpty) return; // already loaded
    try {
      final movies = await Get.find<MovieService>().getTrending();
      loginPosters = movies.map((movie) => movie.posterUrl).toList();
      update();
    } catch (e) {
      // Only decoration: if it fails we just show empty dark cards
    }
  }

  // ---------------- Login form ----------------
  final loginFormKey = GlobalKey<FormState>();
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();
  bool hideLoginPassword = true;

  // ---------------- Register form ----------------
  final registerFormKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final registerEmailController = TextEditingController();
  final registerPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool hideRegisterPassword = true;
  bool hideConfirmPassword = true;

  // =====================================================
  // SPLASH: is there a saved token, and is it still valid?
  // =====================================================
  Future<void> checkAuth() async {
    splashError = '';
    update();

    // 1. No token -> Login
    if (!authService.hasToken()) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    // 2. Token exists -> ask the server who we are
    try {
      user = await authService.getMe();
      Get.offAllNamed(AppRoutes.main); // 3. valid -> Home
    } catch (e) {
      if (e is ApiException && e.statusCode == 401) {
        // 4. token expired / invalid -> delete it and go to Login
        authService.logout();
        Get.offAllNamed(AppRoutes.login);
      } else {
        // No internet / server sleeping -> show error + Retry on splash
        splashError = ApiService.errorMessage(e);
        update();
      }
    }
  }

  // =====================================================
  // LOGIN
  // =====================================================
  Future<void> login() async {
    // Runs all validators of the form; stop if one fails
    if (!loginFormKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus(); // hide keyboard

    isLoading = true;
    update();

    try {
      user = await authService.login(
        loginEmailController.text.trim(),
        loginPasswordController.text,
      );
      loginPasswordController.clear();
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      // e.g. 401 "Invalid email or password" comes from the API
      showMessage('Login failed', ApiService.errorMessage(e), isError: true);
    }

    isLoading = false;
    update();
  }

  // =====================================================
  // REGISTER
  // =====================================================
  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isLoading = true;
    update();

    try {
      user = await authService.register(
        nameController.text.trim(),
        registerEmailController.text.trim(),
        registerPasswordController.text,
      );
      nameController.clear();
      registerEmailController.clear();
      registerPasswordController.clear();
      confirmPasswordController.clear();
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      String title = 'Registration failed';
      if (e is ApiException && e.statusCode == 409) {
        title = 'Email already registered'; // 409
      } else if (e is ApiException && e.statusCode == 422) {
        title = 'Please check your details'; // 422 validation error
      }
      showMessage(title, ApiService.errorMessage(e), isError: true);
    }

    isLoading = false;
    update();
  }

  // =====================================================
  // LOGOUT
  // =====================================================
  void logout() {
    authService.logout(); // removes token from GetStorage
    user = null;
    // offAllNamed removes all screens, so the main screen controllers
    // are deleted too and the next user starts with fresh data.
    Get.offAllNamed(AppRoutes.login);
  }

  // ---------------- Show / hide password ----------------
  void toggleLoginPassword() {
    hideLoginPassword = !hideLoginPassword;
    update();
  }

  void toggleRegisterPassword() {
    hideRegisterPassword = !hideRegisterPassword;
    update();
  }

  void toggleConfirmPassword() {
    hideConfirmPassword = !hideConfirmPassword;
    update();
  }

  // ---------------- Validators (same rules as the API) ----------------
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!GetUtils.isEmail(value.trim())) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != registerPasswordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }
}
