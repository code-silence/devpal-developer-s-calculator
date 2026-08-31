import 'package:flutter/material.dart';

class AppTheme {
  // Developer palette: Neon Cyan, Electric Violet, Emerald, Amber, Pink
  static const Color cyanAccent = Color(0xFF00E5FF);
  static const Color purpleAccent = Color(0xFF9D4EDD);
  static const Color greenAccent = Color(0xFF00F5D4);
  static const Color amberAccent = Color(0xFFFFB703);
  static const Color pinkAccent = Color(0xFFF72585);

  static ThemeData dark = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF0B0F19),
    colorScheme: ColorScheme.dark(
      surface: const Color(0xFF131927),
      surfaceContainerHighest: const Color(0xFF1E2638),
      primary: cyanAccent,
      onPrimary: Colors.black,
      primaryContainer: const Color(0xFF003543),
      onPrimaryContainer: cyanAccent,
      secondary: purpleAccent,
      secondaryContainer: const Color(0xFF2C134B),
      onSecondaryContainer: const Color(0xFFE0AAFF),
      onSurface: const Color(0xFFE2E8F0),
      onSurfaceVariant: const Color(0xFF94A3B8),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF131927),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
    ),
  );

  static ThemeData light = dark; // Defaulting to dark for full IDE dev vibe
}