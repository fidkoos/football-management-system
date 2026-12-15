import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const ink = Color(0xFF0B1F4D);
  static const textDim = Color(0xFF5B6B94);
  static const navy = Color(0xFF0B2A6F);
  static const blue = Color(0xFF1D4ED8);
  static const sky = Color(0xFF3B82F6);
  static const pale = Color(0xFFDCE8FF);
  static const mist = Color(0xFFF1F6FF);
  static const border = Color(0xFFD6E2FF);
  static const green = Color(0xFF0E9F6E);
  static const gold = Color(0xFFD99100);
  static const red = Color(0xFFE5484D);

  static const blueGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF0B2A6F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const redGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFF7F1D1D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

ThemeData buildTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    colorScheme: const ColorScheme.light(
      primary: AppColors.blue,
      secondary: AppColors.sky,
      surface: Colors.white,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: AppColors.blue,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 2),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.blue,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}