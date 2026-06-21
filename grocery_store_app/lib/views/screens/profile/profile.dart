import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/constants/app_typography.dart';
import 'package:grocery_store_app/routes/route_names.dart';
import 'package:grocery_store_app/views/widgets/profile_photo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          // White background for the entire screen
          Container(height: h, width: w, color: Colors.white),

          // Green container (top section)
          Container(height: h * 0.3, width: w, color: AppColors.primary),

          // Main content
          Column(
            children: [
              // Top section (app bar and profile photo)
              Container(
                height: h * 0.3,
                width: w,
                color: Colors.transparent,
                child: Column(
                  children: [
                    // App bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(15, 50, 15, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Profile',
                            style: AppTypography.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                            ),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.edit, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withOpacity(0.2),
                              padding: const EdgeInsets.all(10),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Profile photo and basic info
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: Row(
                        children: [
                          ProfilePhoto(
                            radius: 50,
                            bgColor: AppColors.background.withOpacity(0.3),
                            iconColor: AppColors.background,
                            imgUrl: '',
                          ),
                          const SizedBox(width: 15),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'John Doe',
                                style: AppTypography.textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '5551234567',
                                style: AppTypography.textTheme.bodyMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Menu options
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Column(
                        children: [
                          _buildMenuItem(
                            Icons.person_outline_rounded,
                            'Edit Profile',
                            () => Get.toNamed(RouteNames.editProfile),
                          ),
                          _buildMenuItem(
                            Icons.history,
                            'Order History',
                            () => Get.toNamed(RouteNames.orderHistory),
                          ),
                          _buildMenuItem(
                            Icons.payment,
                            'Payment Methods',
                            () => Get.toNamed(RouteNames.paymentMethod),
                          ),
                          _buildMenuItem(
                            Icons.help_outline,
                            'Help & Support',
                            () => Get.toNamed(RouteNames.helpAndSupport),
                          ),
                          _buildMenuItem(
                            Icons.settings,
                            'Settings',
                            () => Get.toNamed(RouteNames.setting),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Helper method to build menu items
  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: Card(
        color: AppColors.background,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: AppColors.primary),
          title: Text(title),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
        ),
      ),
    );
  }
}
