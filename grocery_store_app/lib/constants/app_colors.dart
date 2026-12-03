import 'package:flutter/material.dart';

class AppColors {
  // Primary Color Palette — GroceryStore (Figma "soft green" brand).
  static const Color primary = Color(0xFF3EAB70); // buttons / brand
  static const Color primaryDark = Color(0xFF1F7A3E); // emphasis / leaf
  static const Color primaryLight = Color(0xFF74C49A); // soft accents
  static const Color mint = Color(0xFFE7F6EC); // logo circle / badge bg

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

  // ─── Dark theme palette ────────────────────────────────────────────────────
  // White surfaces become black and text becomes white; the brand green is
  // deliberately unchanged so it reads identically in both themes.
  static const Color darkBackground = Color(0xFF000000);
  /// Cards/sheets sit a touch above pure black so edges stay visible.
  static const Color darkSurface = Color(0xFF121212);
  static const Color darkSurfaceHigh = Color(0xFF1C1C1E);
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFFB5B5B5);
  static const Color darkTextDisabled = Color(0xFF6E6E6E);
  static const Color darkBorder = Color(0xFF2C2C2E);
  static const Color darkDivider = Color(0xFF242426);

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
