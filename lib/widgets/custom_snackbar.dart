import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

// Small helper so every message looks the same.
void showMessage(String title, String message, {bool isError = false}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: isError ? AppColors.error : AppColors.card,
    colorText: Colors.white,
    margin: const EdgeInsets.all(16),
    duration: const Duration(seconds: 3),
  );
}
