import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ink = Color(0xFF201D35);
  static const plum = Color(0xFF5B4BC4);
  static const teal = Color(0xFF12A892);
  static const coral = Color(0xFFFF755E);
  static const sunshine = Color(0xFFFFC857);
  static const canvas = Color(0xFFF7F5FC);
  static const lilac = Color(0xFFECE8FF);

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: plum,
          brightness: Brightness.light,
        ).copyWith(
          primary: plum,
          onPrimary: Colors.white,
          secondary: teal,
          onSecondary: Colors.white,
          tertiary: coral,
          onTertiary: ink,
          surface: Colors.white,
          surfaceContainerLow: const Color(0xFFF2EFFB),
          surfaceContainerHighest: const Color(0xFFEAE7F4),
          outline: const Color(0xFFE3DFEF),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: Typography.material2021().black.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE3DFEF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: plum, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: plum,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: lilac,
        elevation: 8,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: plum,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  static Color eventAccent(String category) => switch (category) {
    'Film' => const Color(0xFF7666E8),
    'Music' => const Color(0xFFEF6A7B),
    'Community' => const Color(0xFF12A892),
    _ => coral,
  };

  static IconData eventIcon(String category) => switch (category) {
    'Film' => Icons.movie_creation_outlined,
    'Music' => Icons.graphic_eq_rounded,
    'Community' => Icons.storefront_rounded,
    _ => Icons.celebration_rounded,
  };
}
