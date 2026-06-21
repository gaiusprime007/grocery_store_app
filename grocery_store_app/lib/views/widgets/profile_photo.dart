import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/configs/helper_methods/helper_methods.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/controllers/profile_controller/profile_controller.dart';

class ProfilePhoto extends StatelessWidget {
  final double radius;
  final String? imgUrl;
  final File? imageFile;
  final bool editable;
  final Color? iconColor;
  final Color? bgColor;
  ProfilePhoto({
    super.key,
    required this.radius,
    this.imgUrl,
    this.imageFile,
    this.editable = false,
    this.iconColor,
    this.bgColor,
  });

  final controller = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (editable) {
          showImageSourceSheet();
        }
      },
      child: Obx(() {
        final imageFile = controller.selectedImage.value;
        final isUploading = controller.isUploadingPhoto.value;

        return Stack(
          children: [
            // Avatar
            CircleAvatar(
              radius: radius,
              backgroundColor: bgColor ?? AppColors.primary.withOpacity(0.3),
              backgroundImage: imageFile != null
                  ? FileImage(imageFile) as ImageProvider
                  : (imgUrl != null && imgUrl!.isNotEmpty)
                  ? NetworkImage(HelperMethods.fullUrl(imgUrl!))
                  : null,
              child: (imageFile == null && (imgUrl == null || imgUrl!.isEmpty))
                  ? Icon(
                      Icons.person_outline_rounded,
                      size: radius,
                      color: iconColor ?? AppColors.primary,
                    )
                  : null,
            ),

            //  Uploading indicator
            if (isUploading)
              Positioned.fill(
                child: CircleAvatar(
                  radius: radius,
                  backgroundColor: Colors.black45,
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),

            // Edit badge
            if (editable && !isUploading)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  void showImageSourceSheet() {
    final controller = Get.find<ProfileController>();
    // UploadProfilePhotoWidget();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Profile Photo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Take a photo'),
                onTap: () {
                  // controller.pickImage(ImageSource.camera);
                  // Get.back();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: AppColors.primary),
                title: const Text('Choose from gallery'),
                onTap: () {
                  // Get.back();
                  // controller.pickImage(ImageSource.gallery);
                },
              ),
              // Remove photo option if one is selected
              Obx(
                () => controller.selectedImage.value != null
                    ? ListTile(
                        leading: const Icon(Icons.delete, color: Colors.red),
                        title: const Text(
                          'Remove photo',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () {
                          controller.selectedImage.value = null;
                          // Get.back();
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
