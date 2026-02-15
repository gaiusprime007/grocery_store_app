// import 'package:flutter/material.dart';
// import 'app_colors.dart';
// import 'app_typography.dart';
// import 'app_theme_extension.dart';

// class AppTheme {
//   // Light Theme
//   static ThemeData get lightTheme {
//     return ThemeData(
//       useMaterial3: true,
//       colorScheme: const ColorScheme.light(
//         // Primary Colors
//         primary: AppColors.primary,
//         onPrimary: Colors.white,
//         primaryContainer: Color(0xFFD6E4FF),
//         onPrimaryContainer: Color(0xFF001A43),
        
//         // Secondary Colors
//         secondary: AppColors.secondary,
//         onSecondary: Colors.white,
//         secondaryContainer: Color(0xFFE8DEFF),
//         onSecondaryContainer: Color(0xFF22005D),
        
//         // Surface Colors
//         surface: AppColors.surface,
//         onSurface: AppColors.textPrimary,
//         surfaceVariant: Color(0xFFF5F5F5),
//         onSurfaceVariant: AppColors.textSecondary,
        
//         // Background
//         background: AppColors.background,
//         onBackground: AppColors.textPrimary,
        
//         // Error
//         error: AppColors.error,
//         onError: Colors.white,
//         errorContainer: Color(0xFFFFDAD6),
//         onErrorContainer: Color(0xFF410002),
        
//         // Outline
//         outline: AppColors.border,
//         outlineVariant: Color(0xFFC7C7C7),
        
//         // Additional
//         shadow: Color(0x0A000000),
//         scrim: Color(0x66000000),
//         inverseSurface: Color(0xFF2F3033),
//         onInverseSurface: Color(0xFFF1F1F1),
//         inversePrimary: Color(0xFFABC7FF),
//         surfaceTint: AppColors.primary,
//       ),
      
//       // Typography
//       textTheme: AppTypography.textTheme,
//       typography: Typography.material2021(
//         platform: TargetPlatform.iOS,
//       ),
      
//       // Icon Theme
//       iconTheme: const IconThemeData(
//         color: AppColors.textSecondary,
//         size: 24,
//       ),
//       iconButtonTheme: IconButtonThemeData(
//         style: IconButton.styleFrom(
//           foregroundColor: AppColors.primary,
//         ),
//       ),
      
//       // App Bar
//       appBarTheme: const AppBarTheme(
//         backgroundColor: AppColors.surface,
//         foregroundColor: AppColors.textPrimary,
//         elevation: 0,
//         surfaceTintColor: Colors.transparent,
//         centerTitle: false,
//         titleTextStyle: TextStyle(
//           fontSize: 20,
//           fontWeight: FontWeight.w600,
//           color: AppColors.textPrimary,
//         ),
//       ),
      
//       // Bottom Navigation
//       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//         backgroundColor: AppColors.surface,
//         selectedItemColor: AppColors.primary,
//         unselectedItemColor: AppColors.textSecondary,
//         elevation: 8,
//         type: BottomNavigationBarType.fixed,
//       ),
      
//       // Card
//       cardTheme: CardTheme(
//         color: AppColors.surface,
//         elevation: 0,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//           side: const BorderSide(color: AppColors.border),
//         ),
//         margin: EdgeInsets.zero,
//       ),
      
//       // Button Themes
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primary,
//           foregroundColor: Colors.white,
//           disabledBackgroundColor: AppColors.textDisabled,
//           elevation: 0,
//           textStyle: AppTypography.buttonLarge,
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//       ),
      
//       outlinedButtonTheme: OutlinedButtonThemeData(
//         style: OutlinedButton.styleFrom(
//           foregroundColor: AppColors.primary,
//           side: const BorderSide(color: AppColors.primary),
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ),
//       ),
      
//       textButtonTheme: TextButtonThemeData(
//         style: TextButton.styleFrom(
//           foregroundColor: AppColors.primary,
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         ),
//       ),
      
//       // Input Decoration
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.all(16),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: AppColors.border),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: AppColors.primary, width: 2),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: AppColors.error),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: AppColors.error, width: 2),
//         ),
//         labelStyle: const TextStyle(
//           color: AppColors.textSecondary,
//         ),
//         hintStyle: const TextStyle(
//           color: AppColors.textDisabled,
//         ),
//         errorStyle: const TextStyle(
//           color: AppColors.error,
//         ),
//       ),
      
//       // Dialog
//       dialogTheme: DialogTheme(
//         backgroundColor: AppColors.surface,
//         elevation: 24,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         titleTextStyle: AppTypography.textTheme.titleLarge,
//         contentTextStyle: AppTypography.textTheme.bodyMedium,
//       ),
      
//       // Divider
//       dividerTheme: const DividerThemeData(
//         color: AppColors.divider,
//         thickness: 1,
//         space: 0,
//       ),
      
//       // Chip
//       chipTheme: const ChipThemeData(
//         backgroundColor: Color(0xFFF5F5F5),
//         selectedColor: AppColors.primary,
//         checkmarkColor: Colors.white,
//         labelStyle: TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w500,
//         ),
//         padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       ),
      
//       // Tab Bar
//       tabBarTheme: const TabBarTheme(
//         labelColor: AppColors.primary,
//         unselectedLabelColor: AppColors.textSecondary,
//         indicatorSize: TabBarIndicatorSize.tab,
//         labelStyle: TextStyle(
//           fontWeight: FontWeight.w600,
//         ),
//       ),
      
//       // Custom Theme Extensions
//       extensions: <ThemeExtension<dynamic>>[
//         AppThemeExtension.light(),
//       ],
//     );
//   }
  
//   // Dark Theme
//   static ThemeData get darkTheme {
//     final lightTheme = AppTheme.lightTheme;
    
//     return lightTheme.copyWith(
//       useMaterial3: true,
//       colorScheme: const ColorScheme.dark(
//         // Primary Colors
//         primary: Color(0xFFABC7FF),
//         onPrimary: Color(0xFF002C6A),
//         primaryContainer: Color(0xFF004299),
//         onPrimaryContainer: Color(0xFFD6E4FF),
        
//         // Secondary Colors
//         secondary: Color(0xFFCEBDFF),
//         onSecondary: Color(0xFF3700B3),
//         secondaryContainer: Color(0xFF4F378A),
//         onSecondaryContainer: Color(0xFFE8DEFF),
        
//         // Surface Colors
//         surface: Color(0xFF1E1E1E),
//         onSurface: Color(0xFFE0E0E0),
//         surfaceVariant: Color(0xFF2A2A2A),
//         onSurfaceVariant: Color(0xFFBDBDBD),
        
//         // Background
//         background: Color(0xFF121212),
//         onBackground: Color(0xFFE0E0E0),
        
//         // Error
//         error: Color(0xFFFFB4AB),
//         onError: Color(0xFF690005),
//         errorContainer: Color(0xFF93000A),
//         onErrorContainer: Color(0xFFFFDAD6),
        
//         // Outline
//         outline: Color(0xFF424242),
//         outlineVariant: Color(0xFF424242),
        
//         // Additional
//         shadow: Color(0x1A000000),
//         scrim: Color(0x99000000),
//         inverseSurface: Color(0xFFE0E0E0),
//         onInverseSurface: Color(0xFF2F3033),
//         inversePrimary: Color(0xFF0066FF),
//         surfaceTint: Color(0xFFABC7FF),
//       ),
      
//       // Dark-specific adjustments
//       cardTheme: lightTheme.cardTheme.copyWith(
//         color: const Color(0xFF1E1E1E),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//           side: const BorderSide(color: Color(0xFF424242)),
//         ),
//       ),
      
//       appBarTheme: const AppBarTheme(
//         backgroundColor: Color(0xFF1E1E1E),
//         foregroundColor: Color(0xFFE0E0E0),
//         elevation: 0,
//         surfaceTintColor: Colors.transparent,
//       ),
      
//       inputDecorationTheme: lightTheme.inputDecorationTheme.copyWith(
//         filled: true,
//         fillColor: const Color(0xFF2A2A2A),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: Color(0xFF424242)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: Color(0xFF424242)),
//         ),
//       ),
      
//       bottomNavigationBarTheme: const BottomNavigationBarThemeData(
//         backgroundColor: Color(0xFF1E1E1E),
//         selectedItemColor: Color(0xFFABC7FF),
//         unselectedItemColor: Color(0xFFBDBDBD),
//       ),
      
//       // Dark theme extension
//       extensions: <ThemeExtension<dynamic>>[
//         AppThemeExtension.dark(),
//       ],
//     );
//   }
  
//   // High Contrast Theme (Accessibility)
//   static ThemeData get highContrastTheme {
//     return lightTheme.copyWith(
//       colorScheme: const ColorScheme.highContrastLight(
//         primary: Colors.black,
//         onPrimary: Colors.white,
//         secondary: Colors.black,
//         onSecondary: Colors.white,
//         error: Colors.red,
//         onError: Colors.white,
//       ),
//       textTheme: Typography.blackRedmond,
//     );
//   }
// }