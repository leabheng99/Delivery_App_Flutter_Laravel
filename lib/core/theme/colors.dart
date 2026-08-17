import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color primary = Color(0xFFFF6B00);
  static const Color primaryDark = Color(0xFFE55A00);
  static const Color primaryLight = Color(0xFFFFF3E8);
  static const Color secondary = Colors.white;
  static const Color accent = Color(0xFFFF8A00);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF8A00), Color(0xFFFF6B00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [Color(0xCC000000), Color(0x66000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Backgrounds
  static const Color backgroundLight = Color(0xFFF5F5F7);
  static const Color backgroundDark = Color(0xFF0F0F0F);
  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF1C1C1E);
  static const Color surfaceVariant = Color(0xFFF0F0F2);

  // Text
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF8E8E93);
  static const Color textPrimaryDark = Colors.white;
  static const Color textSecondaryDark = Color(0xFFAEAEB2);

  // Status
  static const Color success = Color(0xFF34C759);
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFFCC00);

  // Shadows & borders
  static Color cardShadow = Colors.black.withOpacity( 0.08);
  static Color divider = const Color(0xFFE5E5EA);
}
