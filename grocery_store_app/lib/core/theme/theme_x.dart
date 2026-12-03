import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../constants/app_colors.dart';

/// Theme-aware colour lookups.
///
/// Screens used to hardcode the light palette (`Colors.white` panels,
/// `AppColors.textPrimary` labels), which meant a dark theme couldn't change
/// them. These resolve against the active theme instead, returning the same
/// light values as before when the light theme is active.
extension ThemeX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Page background.
  Color get bg => Theme.of(this).scaffoldBackgroundColor;

  /// Cards, panels and any surface that used to be plain white.
  Color get surface =>
      isDark ? AppColors.darkSurface : AppColors.surface;

  /// A surface that sits slightly above [surface] (sheets, selected rows).
  Color get surfaceHigh =>
      isDark ? AppColors.darkSurfaceHigh : const Color(0xFFF1F3F2);

  /// Primary body text.
  Color get textPrimary =>
      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

  /// Secondary/supporting text.
  Color get textSecondary =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color get textDisabled =>
      isDark ? AppColors.darkTextDisabled : AppColors.textDisabled;

  Color get border => isDark ? AppColors.darkBorder : AppColors.border;

  Color get divider => isDark ? AppColors.darkDivider : AppColors.divider;

  /// Icon tint. Green throughout the dark theme, per the design; the light
  /// theme keeps its muted grey for non-brand icons.
  Color get icon => isDark ? AppColors.primary : AppColors.textSecondary;

  /// The soft mint used behind avatars/badges — needs a dark counterpart so
  /// the green stays legible on black.
  Color get mint => isDark ? const Color(0xFF14301F) : AppColors.mint;

  /// Status-bar glyph brightness for the active theme.
  ///
  /// `AppBarTheme.systemOverlayStyle` only applies on screens that actually
  /// have an AppBar — the tab screens don't, so they need this applied
  /// explicitly (see the shells' `AnnotatedRegion`) or iOS keeps painting dark
  /// glyphs onto the dark theme's black.
  SystemUiOverlayStyle get overlayStyle => isDark
      ? const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        )
      : const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        );
}
