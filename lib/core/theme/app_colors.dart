import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF673AB7); // Deep Purple
  static const Color primaryDark = Color(0xFF512DA8);
  static const Color primaryLight = Color(0xFF9575CD);

  // Accent Colors
  static const Color accent = Color(0xFFFFC107); // Amber
  static const Color accentDark = Color(0xFFFFA000);
  static const Color accentLight = Color(0xFFFFD54F);

  // Background Colors
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Gradient Colors
  static const List<Color> primaryGradient = [
    Color(0xFF673AB7),
    Color(0xFF9575CD),
  ];

  static const List<Color> accentGradient = [
    Color(0xFFFFC107),
    Color(0xFFFFD54F),
  ];

  static const List<Color> darkOverlay = [
    Color(0x00000000),
    Color(0xCC000000),
  ];

  // Card Colors
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF2C2C2C);

  // Divider
  static const Color divider = Color(0xFFE0E0E0);
  static const Color dividerDark = Color(0xFF424242);

  // Icon Colors
  static const Color iconLight = Color(0xFF757575);
  static const Color iconDark = Color(0xFFBDBDBD);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF2C2C2C);
  static const Color shimmerHighlightDark = Color(0xFF3A3A3A);
}
