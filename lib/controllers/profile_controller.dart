import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/custom_snackbar.dart';
import 'auth_controller.dart';

// GET /profile, PUT /profile and logout
class ProfileController extends GetxController {
  final AuthService authService = Get.find<AuthService>();

  UserModel? profile;
  bool isLoading = false;
  String errorMessage = '';

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  bool isSaving = false;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    // Show the big spinner only the first time
    isLoading = profile == null;
    errorMessage = '';
    update();

    try {
      profile = await authService.getProfile();
      nameController.text = profile!.name;
    } catch (e) {
      errorMessage = ApiService.errorMessage(e);
    }

    isLoading = false;
    update();
  }

  Future<void> updateName() async {
    if (!formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isSaving = true;
    update();

    try {
      profile = await authService.updateProfile(nameController.text.trim());

      // Also update the name shown on Home ("Good evening, ...")
      final authController = Get.find<AuthController>();
      authController.user = profile;
      authController.update();

      showMessage('Profile', 'Your name was updated.');
      // PUT returns the profile; reload to be sure the stats are included
      fetchProfile();
    } catch (e) {
      showMessage('Update failed', ApiService.errorMessage(e), isError: true);
    }

    isSaving = false;
    update();
  }

  void logout() {
    Get.find<AuthController>().logout();
  }
}
