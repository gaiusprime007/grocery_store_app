import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../views/widgets/header.dart';
import '../../../views/widgets/logo.dart';

/// Pure visual shown while [AuthBloc] is in `AuthUnknown` (resolving the stored
/// token). The `AuthGate` swaps it for the right home once the session resolves.
/// (Old version used a GetX `SplashController`; removed.)
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Logo(imageUrl: 'assets/images/logo_main.png', radius: 56),
            const SizedBox(height: 20),
            const HeaderWidget(
              label: 'GroceryStore',
              fontSize: 30,
              fontColor: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 6),
            Text(
              'Fresh from the farm',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
