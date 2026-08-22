import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryOrange = Color(0xFFFF8A65);
  static const Color lightOrange = Color(0xFFFFAB91);
  static const Color darkOrange = Color(0xFFE64A19);

  // Secondary Colors
  static const Color secondaryOrange = Color(0xFFFFCC02);
  static const Color accentOrange = Color(0xFFFFB74D);

  // Light Theme Colors
  static const Color backgroundLight = Color(0xFFFFF8F5);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFF3E0);
  static const Color textPrimaryLight = Color(0xFF424242);
  static const Color textSecondaryLight = Color(0xFF757575);
  static const Color textLightGray = Color(0xFFBDBDBD);

  // Dark Theme Colors
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2D2D2D);
  static const Color textPrimaryDark = Color(0xFFE0E0E0);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color textLightDark = Color(0xFF808080);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFF44336);
  static const Color info = Color(0xFF2196F3);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryOrange, lightOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadow Colors
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x1AFFFFFF);

  // Get theme-aware colors
  static Color getBackgroundColor(bool isDark) {
    return isDark ? backgroundDark : backgroundLight;
  }

  static Color getSurfaceColor(bool isDark) {
    return isDark ? surfaceDark : surfaceLight;
  }

  static Color getCardColor(bool isDark) {
    return isDark ? cardDark : backgroundWhite;
  }

  static Color getTextPrimary(bool isDark) {
    return isDark ? textPrimaryDark : textPrimaryLight;
  }

  static Color getTextSecondary(bool isDark) {
    return isDark ? textSecondaryDark : textSecondaryLight;
  }

  static Color getTextLight(bool isDark) {
    return isDark ? textLightDark : textLightGray;
  }

  static Color getShadow(bool isDark) {
    return isDark ? shadowDark : shadowLight;
  }

  static LinearGradient getBackgroundGradient(bool isDark) {
    return LinearGradient(
      colors:
          isDark
              ? [backgroundDark, surfaceDark]
              : [backgroundLight, surfaceLight],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}
