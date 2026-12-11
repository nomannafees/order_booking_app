import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme:  AppBarTheme(
        backgroundColor: AppColors.primary.withAlpha(25),
        surfaceTintColor: Colors.transparent, // removes the green tint
        elevation: 0,
        scrolledUnderElevation: 0, // no color change when the list scrolls under it
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.primary.withAlpha(25),
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, width: 1.5),
        errorBorder: _border(AppColors.error, width: 1.5),
        focusedErrorBorder: _border(AppColors.error, width: 1.5),
        labelStyle: const TextStyle(color: AppColors.textGrey),
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 14),
      ),
    );
  }
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF1E1E1E),
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        indicatorColor: AppColors.primary.withValues(alpha: 0.25),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        enabledBorder: _border(const Color(0xFF3A3A3A)),
        disabledBorder: _border(const Color(0xFF3A3A3A)),
        focusedBorder: _border(AppColors.primary, width: 1.5),
        errorBorder: _border(const Color(0xFFFF6B6B), width: 1.5),
        focusedErrorBorder: _border(const Color(0xFFFF6B6B), width: 1.5),
        labelStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        errorStyle: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 14),
      ),
    );
  }
}