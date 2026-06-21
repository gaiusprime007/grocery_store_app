// MOdes
// Loading state (while fetching and checking currentUser)
// Once loaded(It navigates to the approprate sccreen)
// Basically checks if UserSigningIN/UserSignedINSuccessfully/UserSignINFailed

// Requires a block, because there is a stream of data
// Calls user/me, if user/me fails/ calls refreshtoken, then saves token


import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:grocery_store_app/constants/app_colors.dart';
import 'package:grocery_store_app/views/controllers/auth/splash_controller.dart';
import 'package:grocery_store_app/views/widgets/header.dart';
import 'package:grocery_store_app/views/widgets/logo.dart';

class SplashScreen extends StatelessWidget {
  SplashScreen({super.key});

  final controller = Get.find<SplashController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Logo(imageUrl: 'assets/images/logo_main.png', radius: 50),
              SizedBox(width: 15),
              HeaderWidget(
                label: 'Grocery Store',
                fontSize: 28,
                fontColor: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
