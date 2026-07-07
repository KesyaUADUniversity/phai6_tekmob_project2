import 'package:flutter/material.dart';

class AppTheme {
  static const primary = Color(0xFF2E8B57);
  static const secondary = Color(0xFF57C785);
  static const background = Color(0xFFF6FBF8);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: secondary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}