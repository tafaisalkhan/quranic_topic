import 'package:flutter/material.dart';

class AppTheme {
  static const Color emerald = Color(0xFF0F5E4D);
  static const Color cream = Color(0xFFFAF6EE);
  static const Color creamCard = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFC8A24B);
  static const Color inkDark = Color(0xFF1A2421);
  static const Color inkMuted = Color(0xFF5A6965);

  static const Color darkBg = Color(0xFF0E1715);
  static const Color darkSurface = Color(0xFF162420);
  static const Color darkText = Color(0xFFF3EFE6);

  static ThemeData lightTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.light,
      primary: emerald,
      secondary: gold,
      surface: cream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: emerald,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: creamCard,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: gold.withValues(alpha: 0.25)),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: inkDark),
        titleLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: inkDark),
        bodyLarge: TextStyle(fontSize: 15, height: 1.5, color: inkDark),
        bodyMedium: TextStyle(fontSize: 13, height: 1.45, color: inkMuted),
      ),
    );
  }

  static ThemeData darkTheme() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.dark,
      primary: const Color(0xFF2EA38A),
      secondary: gold,
      surface: darkBg,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: darkText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: darkSurface,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: gold.withValues(alpha: 0.25)),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: darkText),
        titleLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: darkText),
        bodyLarge: TextStyle(fontSize: 15, height: 1.5, color: darkText),
        bodyMedium: TextStyle(fontSize: 13, height: 1.45, color: Color(0xFFB0C4BE)),
      ),
    );
  }

  static const TextStyle arabicAyahStyle = TextStyle(
    fontSize: 26,
    height: 1.9,
    fontWeight: FontWeight.w600,
  );
}
