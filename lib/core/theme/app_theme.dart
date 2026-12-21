import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF182230);
  static const muted = Color(0xFF778196);
  static const line = Color(0xFFE7EAF0);
  static const canvas = Color(0xFFF7F8FC);
  static const violet = Color(0xFF5B5FEF);
  static const violetSoft = Color(0xFFEEEDFF);
}

abstract final class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.violet,
            brightness: Brightness.light,
          ).copyWith(
            primary: AppColors.violet,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: AppColors.ink, fontSize: 14),
        titleMedium: TextStyle(
          color: AppColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
