import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF10B981);
  static const Color secondary = Color(0xFFD6F6D5);
  static const Color secondaryDark = Color(0xFFBFF4BE);
  static const Color primaryDark = Color(0xFF059669);
  static const Color primaryLight = Color(0xFF14D79B);

  static const Color textDark = Color(0xFF1C1B1F);
  static const Color textGrey = Color(0xFF6B7280);
  static const Color border = Color(0xFF14D79B);
  static const Color error = Color(0xFFB3261E);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [secondary, secondaryDark],
  );
}