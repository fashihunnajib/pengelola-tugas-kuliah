import 'package:flutter/material.dart';

class AppTheme {
  static const Color seedColor = Color(0xFF1E3A5F);

  static const List<int> courseColors = [
    0xFF2563EB,
    0xFF0F766E,
    0xFFD97706,
    0xFFDC2626,
    0xFF7C3AED,
    0xFF0284C7,
  ];

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.light,
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: Brightness.dark,
      ),
      cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    );
  }
}
