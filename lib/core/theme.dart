import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF4A3F3F);
  static const Color surface = Color(0xFF5A4E4E);
  static const Color surfaceLight = Color(0xFF6B5E5E);
  static const Color accentPink = Color(0xFFF4A7B9);
  static const Color accentPinkLight = Color(0xFFFADDE5);
  static const Color accentPinkDark = Color(0xFFD4748A);
  static const Color textPrimary = Color(0xFFF5F0EE);
  static const Color textSecondary = Color(0xFFC8B8B8);
  static const Color textOnPink = Color(0xFF5A2A38);
  static const Color textDisabled = Color(0xFF8A7A7A);
  static const Color success = Color(0xFF7BC99A);
  static const Color error = Color(0xFFE07070);
  static const Color warning = Color(0xFFE8C57A);
  static const Color info = Color(0xFF7AB5D4);
  static const Color starFilled = Color(0xFFF4A7B9);
  static const Color starEmpty = Color(0xFF8A7A7A);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.light(
        primary: AppColors.accentPink,
        onPrimary: AppColors.textOnPink,
        secondary: AppColors.accentPinkDark,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.playfairDisplay(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.normal,
          color: AppColors.textPrimary,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.normal,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
