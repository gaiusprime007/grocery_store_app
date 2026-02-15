import 'package:flutter/material.dart';

class AppColors {
  // Primary Color Palette
  static const Color primary = Color.fromARGB(255, 38, 156, 49);
  static const Color primaryDark = Color(0xFF0052CC);
  static const Color primaryLight = Color(0xFF3385FF);

  // Secondary Color Palette
  static const Color secondary = Color.fromARGB(255, 217, 219, 216);
  static const Color secondaryDark = Color(0xFF5538CC);

  // Semantic Colors
  static const Color success = Color(0xFF00C853);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Neutral Colors
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF212121);

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textDisabled = Color(0xFF9E9E9E);

  // Border & Divider
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);

  // Interactive States
  static const Color hover = Color(0x0A000000);
  static const Color focus = Color(0x1A0066FF);
  static const Color pressed = Color(0x14000000);
  static const Color selected = Color(0x140066FF);

  // Elevation Overlays
  static const Color elevationOverlay = Color(0x0A000000);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.white, Color(0xFFF5F5F5)],
  );
}
