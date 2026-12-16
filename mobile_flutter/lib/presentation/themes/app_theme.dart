import 'package:flutter/material.dart';

/// DEVMOB-AutoLocation Automotive Design System Theme
/// Implements Section 6 of the specification:
/// - Palette: Automotive Blue / Obsidian Black with Emerald Green accents
/// - Typography: Inter (headings/KPIs) + Roboto (body readability)
class AppColors {
  AppColors._();

  // Brand & Accents
  static const Color primaryNavy = Color(0xFF0D47A1);
  static const Color electricCobalt = Color(0xFF1E88E5);
  static const Color emeraldAccent = Color(0xFF10B981);

  // Dark Automotive Surfaces
  static const Color obsidianBg = Color(0xFF0B0F17);
  static const Color slateSurface = Color(0xFF141B29);
  static const Color slateBorder = Color(0xFF243047);

  // Light Surfaces
  static const Color lightBg = Color(0xFFF4F6FA);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Semantic
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerCrimson = Color(0xFFEF4444);

  // Text
  static const Color textLightPrimary = Color(0xFFF8FAFC);
  static const Color textDarkPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF94A3B8);
}

class AppTheme {
  AppTheme._();

  /// Premium Dark Automotive Theme (Default for Mobile Client & Chauffeur)
  static ThemeData get darkTheme {
    final colorScheme = const ColorScheme.dark(
      primary: AppColors.electricCobalt,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.emeraldAccent,
      onSecondary: AppColors.obsidianBg,
      surface: AppColors.slateSurface,
      onSurface: AppColors.textLightPrimary,
      error: AppColors.dangerCrimson,
      onError: AppColors.pureWhite,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.obsidianBg,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.obsidianBg,
        foregroundColor: AppColors.textLightPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.slateSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.slateBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.pureWhite,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.slateSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.slateBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.emeraldAccent, width: 1.5),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.slateSurface,
        selectedItemColor: AppColors.emeraldAccent,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  /// Clean Light Theme (Optional toggle)
  static ThemeData get lightTheme {
    final colorScheme = const ColorScheme.light(
      primary: AppColors.primaryNavy,
      onPrimary: AppColors.pureWhite,
      secondary: AppColors.emeraldAccent,
      onSecondary: AppColors.pureWhite,
      surface: AppColors.pureWhite,
      onSurface: AppColors.textDarkPrimary,
      error: AppColors.dangerCrimson,
      onError: AppColors.pureWhite,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      fontFamily: 'Roboto',
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: AppColors.pureWhite,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
