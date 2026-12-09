import 'package:flutter/material.dart';

class AppTheme {
  static const Color forest = Color(0xFF245447);
  static const Color canvas = Color(0xFFF7F7F2);

  static TextStyle? _scale(TextStyle? style, double fallbackSize, Color color) {
    if (style == null) return null;
    return style.copyWith(
      fontSize: (style.fontSize ?? fallbackSize) * 1.06,
      color: style.color ?? color,
    );
  }

  static ThemeData _roomier(ThemeData base, {required Color background, required Color foreground}) {
    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: base.textTheme.copyWith(
        displayLarge: _scale(base.textTheme.displayLarge, 57, foreground),
        displayMedium: _scale(base.textTheme.displayMedium, 45, foreground),
        displaySmall: _scale(base.textTheme.displaySmall, 36, foreground),
        headlineLarge: _scale(base.textTheme.headlineLarge, 32, foreground),
        headlineMedium: _scale(base.textTheme.headlineMedium, 28, foreground),
        headlineSmall: _scale(base.textTheme.headlineSmall, 24, foreground),
        titleLarge: _scale(base.textTheme.titleLarge, 22, foreground),
        titleMedium: _scale(base.textTheme.titleMedium, 16, foreground),
        titleSmall: _scale(base.textTheme.titleSmall, 14, foreground),
        bodyLarge: _scale(base.textTheme.bodyLarge, 16, foreground),
        bodyMedium: _scale(base.textTheme.bodyMedium, 14, foreground),
        bodySmall: _scale(base.textTheme.bodySmall, 12, foreground),
        labelLarge: _scale(base.textTheme.labelLarge, 14, foreground),
        labelMedium: _scale(base.textTheme.labelMedium, 12, foreground),
        labelSmall: _scale(base.textTheme.labelSmall, 11, foreground),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: foreground,
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: base.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        constraints: const BoxConstraints(minHeight: 58),
        labelStyle: const TextStyle(fontSize: 16),
        hintStyle: const TextStyle(fontSize: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 12,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.light,
      surface: Colors.white,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return _roomier(base, background: canvas, foreground: const Color(0xFF18231F));
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.dark,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return _roomier(base, background: scheme.surface, foreground: scheme.onSurface);
  }
}
