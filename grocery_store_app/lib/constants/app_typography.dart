import 'package:flutter/material.dart';
import 'package:grocery_store_app/constants/app_colors.dart';

class AppTypography {
  // Font Families
  static const String fontFamilyPrimary = 'Inter';
  static const String fontFamilySecondary = 'Roboto';
  static const String fontFamilyMonospace = 'RobotoMono';
  
  // Text Styles - Using TextTheme for consistency
  static TextTheme get textTheme => const TextTheme(
    // Headlines
    displayLarge: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 57,
      fontWeight: FontWeight.w400,
      height: 1.12,
      letterSpacing: -0.25,
    ),
    displayMedium: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 45,
      fontWeight: FontWeight.w400,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 36,
      fontWeight: FontWeight.w400,
      height: 1.22,
    ),
    
    // Titles
    titleLarge: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 22,
      fontWeight: FontWeight.w500,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.5,
      letterSpacing: 0.15,
    ),
    titleSmall: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
      letterSpacing: 0.1,
    ),
    
    // Body
    bodyLarge: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: 0.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.43,
      letterSpacing: 0.25,
    ),
    bodySmall: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.33,
      letterSpacing: 0.4,
    ),
    
    // Labels
    labelLarge: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.43,
      letterSpacing: 0.1,
    ),
    labelMedium: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.33,
      letterSpacing: 0.5,
    ),
    labelSmall: TextStyle(
      fontFamily: fontFamilyPrimary,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 1.45,
      letterSpacing: 0.5,
    ),
  );
  
  // Additional Custom Text Styles
  static TextStyle get buttonLarge => textTheme.labelLarge!.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );
  
  static TextStyle get caption => textTheme.bodySmall!.copyWith(
    fontSize: 11,
    color: AppColors.textSecondary,
  );
  
  static TextStyle get overline => textTheme.labelSmall!.copyWith(
    letterSpacing: 1.5,
    fontWeight: FontWeight.w400,
  );
}