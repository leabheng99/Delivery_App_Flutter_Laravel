import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';
import '../constants/app_constants.dart';
import 'text_styles.dart';

class AppTheme {
  // ── English theme (Poppins) ──────────────────────────────────────────────
  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        textColor: AppColors.textPrimaryLight,
        bgColor: AppColors.backgroundLight,
        surfaceColor: AppColors.surfaceLight,
        inputFill: Colors.white,
        secondaryText: AppColors.textSecondaryLight,
        shadowOpacity: 0.1,
        useKhmer: false,
      );

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        textColor: AppColors.textPrimaryDark,
        bgColor: AppColors.backgroundDark,
        surfaceColor: AppColors.surfaceDark,
        inputFill: AppColors.surfaceDark,
        secondaryText: AppColors.textSecondaryDark,
        shadowOpacity: 0.3,
        useKhmer: false,
      );

  // ── Khmer theme (Battambang) ─────────────────────────────────────────────
  static ThemeData get lightThemeKhmer => _buildTheme(
        brightness: Brightness.light,
        textColor: AppColors.textPrimaryLight,
        bgColor: AppColors.backgroundLight,
        surfaceColor: AppColors.surfaceLight,
        inputFill: Colors.white,
        secondaryText: AppColors.textSecondaryLight,
        shadowOpacity: 0.1,
        useKhmer: true,
      );

  static ThemeData get darkThemeKhmer => _buildTheme(
        brightness: Brightness.dark,
        textColor: AppColors.textPrimaryDark,
        bgColor: AppColors.backgroundDark,
        surfaceColor: AppColors.surfaceDark,
        inputFill: AppColors.surfaceDark,
        secondaryText: AppColors.textSecondaryDark,
        shadowOpacity: 0.3,
        useKhmer: true,
      );

  // ── Shared builder ───────────────────────────────────────────────────────
  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color textColor,
    required Color bgColor,
    required Color surfaceColor,
    required Color inputFill,
    required Color secondaryText,
    required double shadowOpacity,
    required bool useKhmer,
  }) {
    // Choose font: Battambang (light weight) for KM, Poppins for EN
    final textTheme = useKhmer
        ? GoogleFonts.battambangTextTheme().copyWith(
            displayLarge:  AppTextStyles.h1.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            displayMedium: AppTextStyles.h2.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            displaySmall:  AppTextStyles.h3.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            headlineMedium:AppTextStyles.h4.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            bodyLarge:     AppTextStyles.bodyLarge.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            bodyMedium:    AppTextStyles.bodyMedium.copyWith(color: textColor, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
            bodySmall:     AppTextStyles.bodySmall.copyWith(color: secondaryText, fontFamily: GoogleFonts.battambang().fontFamily, fontWeight: FontWeight.normal),
          )
        : GoogleFonts.poppinsTextTheme().copyWith(
            displayLarge:  AppTextStyles.h1.copyWith(color: textColor),
            displayMedium: AppTextStyles.h2.copyWith(color: textColor),
            displaySmall:  AppTextStyles.h3.copyWith(color: textColor),
            headlineMedium:AppTextStyles.h4.copyWith(color: textColor),
            bodyLarge:     AppTextStyles.bodyLarge.copyWith(color: textColor),
            bodyMedium:    AppTextStyles.bodyMedium.copyWith(color: textColor),
            bodySmall:     AppTextStyles.bodySmall.copyWith(color: secondaryText),
          );

    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: bgColor,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: surfaceColor,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textColor,
        onError: Colors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.h3.copyWith(
          color: textColor,
          fontFamily: useKhmer ? GoogleFonts.battambang().fontFamily : null,
          fontWeight: useKhmer ? FontWeight.normal : null,
        ),
        iconTheme: IconThemeData(color: textColor),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.labelLarge.copyWith(
            fontFamily: useKhmer ? GoogleFonts.battambang().fontFamily : null,
            fontWeight: useKhmer ? FontWeight.normal : null,
          ),
          padding: const EdgeInsets.symmetric(
            vertical: AppConstants.spacingM,
            horizontal: AppConstants.spacingXl,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          elevation: 2,
        ),
      ),
      cardTheme: CardTheme(
        color: surfaceColor,
        elevation: 0,
        shadowColor: Colors.black.withOpacity( shadowOpacity),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          side: isDark
              ? BorderSide(color: Colors.white.withOpacity( 0.06))
              : BorderSide(color: AppColors.divider),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceColor,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: secondaryText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.labelMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
      ),
      dividerTheme: DividerThemeData(color: AppColors.divider, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingL,
          vertical: AppConstants.spacingM,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: BorderSide(color: secondaryText, width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: secondaryText),
      ),
    );
  }
}

