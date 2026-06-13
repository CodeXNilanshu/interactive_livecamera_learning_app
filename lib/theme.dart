import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        background: AppColors.background,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.fredoka(
          fontSize: 48,
          color: AppColors.darkText,
          fontWeight: FontWeight.w400,
        ),
        displayMedium: GoogleFonts.fredoka(
          fontSize: 36,
          color: AppColors.darkText,
          fontWeight: FontWeight.w400,
        ),
        displaySmall: GoogleFonts.fredoka(
          fontSize: 28,
          color: AppColors.darkText,
          fontWeight: FontWeight.w400,
        ),
        headlineMedium: GoogleFonts.fredoka(
          fontSize: 24,
          color: AppColors.darkText,
          fontWeight: FontWeight.w400,
        ),
        titleLarge: GoogleFonts.nunito(
          fontSize: 22,
          color: AppColors.darkText,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 18,
          color: AppColors.darkText,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 16,
          color: AppColors.darkText,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: GoogleFonts.fredoka(fontSize: 22),
          elevation: 4,
        ),
      ),
    );
  }
}
