import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../widgets/api_state_widget.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      builder: (controller) {
        return ApiStateWidget(
          isLoading: controller.isLoading,
          errorMessage: controller.errorMessage,
          onRetry: controller.fetchProfile,
          isEmpty: controller.profile == null,
          emptyMessage: 'Profile not available.',
          child: controller.profile == null
              ? const SizedBox()
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    children: [
                      const Text(
                        'Profile',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _userInfo(),
                      const SizedBox(height: 24),
                      _stats(),
                      const SizedBox(height: 16),
                      _editProfileCard(),
                      const SizedBox(height: 16),
                      _logoutTile(),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _userInfo() {
    final user = controller.profile!;
    return Column(
      children: [
        // Gradient ring with initials
        Container(
          width: 92,
          height: 92,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
          ),
          child: CircleAvatar(
            backgroundColor: AppColors.surface,
            child: Text(
              user.initials,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 30,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          user.email,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        if (user.memberSince.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Member since ${user.memberSince}',
              style:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  // stats.watchlistCount and stats.reviewsCount from GET /profile
  Widget _stats() {
    final user = controller.profile!;
    return Row(
      children: [
        Expanded(
          child: _statCard(
              Icons.bookmark_border, '${user.watchlistCount}', 'In watchlist'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(Icons.rate_review_outlined, '${user.reviewsCount}',
              'Reviews written'),
        ),
      ],
    );
  }

  Widget _statCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PUT /profile { "name": "..." }
  Widget _editProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.edit_outlined, color: AppColors.primary, size: 18),
                SizedBox(width: 8),
                Text(
                  'Edit profile',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CustomTextField(
              label: 'Display name',
              hint: 'Your name',
              controller: controller.nameController,
              prefixIcon: Icons.person_outline,
              // same rule as register: at least 2 characters
              validator: Get.find<AuthController>().validateName,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Save changes',
              isLoading: controller.isSaving,
              onPressed: controller.updateName,
            ),
          ],
        ),
      ),
    );
  }

  Widget _logoutTile() {
    return Material(
      color: AppColors.error.withOpacity(0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: controller.logout,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.logout, color: AppColors.error),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Log out',
                  style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.error),
            ],
          ),
        ),
      ),
    );
  }
}
