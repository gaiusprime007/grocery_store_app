import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';

import '../../../constants/app_colors.dart';
import '../../../core/widgets/leaf_logo.dart';

/// Pure visual shown while [AuthBloc] is in `AuthUnknown` (resolving the stored
/// token). Matches the Figma: clean white, leaf-in-mint logo, brand name.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LeafLogo(size: 120),
            const SizedBox(height: 24),
            Text(
              'Grocery Store',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Fresh farm products delivered to your door',
              style: TextStyle(color: context.textSecondary),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
