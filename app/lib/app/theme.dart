import 'package:flutter/material.dart';

abstract final class GhosnTheme {
  // Brand palette
  static const _green900 = Color(0xFF1B4332);
  static const _green700 = Color(0xFF2D6A4F);
  static const _green500 = Color(0xFF52B788);
  static const _green200 = Color(0xFFB7E4C7);
  static const _cream = Color(0xFFF8F5F0);
  static const _terracotta = Color(0xFFCC5803);
  static const _sand = Color(0xFFE9C46A);

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _green700,
      onPrimary: Colors.white,
      primaryContainer: _green200,
      onPrimaryContainer: _green900,
      secondary: _terracotta,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFFFDDC1),
      onSecondaryContainer: Color(0xFF5C2000),
      tertiary: _sand,
      onTertiary: _green900,
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: _cream,
      onSurface: Color(0xFF1C1B1A),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Cairo',
      scaffoldBackgroundColor: _cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: _cream,
        foregroundColor: _green900,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _green500, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }

  static ThemeData dark() {
    return light().copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _green900,
      colorScheme: light().colorScheme.copyWith(
        brightness: Brightness.dark,
        surface: _green900,
        onSurface: _cream,
      ),
    );
  }
}
