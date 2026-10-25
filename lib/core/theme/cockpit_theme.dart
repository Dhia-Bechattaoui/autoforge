import 'package:flutter/material.dart';

/// Automotive UI color tokens and theme definitions.
///
/// Tailored for OLED in-car screens, with deep blacks to eliminate glare at night,
/// high-contrast vibrant accents for daytime visibility, and minimal driver distraction.
class CockpitTheme {
  // Primary Cockpit Accents
  static const Color cyanGlow = Color(0xFF00E5FF);
  static const Color electricViolet = Color(0xFF7C4DFF);
  static const Color sportOrange = Color(0xFFFF9100);
  static const Color statusGreen = Color(0xFF00E676);
  static const Color alertRed = Color(0xFFFF3D00);

  // Backgrounds & Surface Card Colors (Dark Night Mode)
  static const Color darkBackground = Color(0xFF080A0F);
  static const Color darkSurface = Color(0xFF111622);
  static const Color darkCard = Color(0xFF181F2E);
  static const Color darkBorder = Color(0xFF242E42);

  // Backgrounds & Surface Card Colors (High-Contrast Day Mode)
  static const Color lightBackground = Color(0xFFECEFF4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF7F9FC);
  static const Color lightBorder = Color(0xFFD8DEE9);

  /// Builds the dark automotive theme.
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: cyanGlow,
        secondary: electricViolet,
        surface: darkSurface,
        error: alertRed,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: darkBorder, width: 1.2),
        ),
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }

  /// Builds the high-visibility daytime automotive theme.
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF0070F3),
        secondary: Color(0xFF5E35B1),
        surface: lightSurface,
        error: alertRed,
      ),
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: lightBorder, width: 1.0),
        ),
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        headlineMedium: TextStyle(fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }
}
