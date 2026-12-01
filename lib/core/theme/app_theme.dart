import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Agrandissement global de la typographie (+8 %).
const double kFontScale = 1.08;

/// Applique l'agrandissement global à une taille de police.
double sp(double size) => size * kFontScale;

/// Thème Material 3 de Heki Clean — police Outfit comme sur le site Heki Africa.
class AppTheme {
  AppTheme._();

  static const fontFamily = 'Outfit';

  static TextTheme _textTheme({
    required Color heading,
    required Color body,
    required Color muted,
  }) {
    TextStyle style(
      double size,
      FontWeight weight,
      Color color, {
      double height = 1.4,
      double? letterSpacing,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: sp(size),
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }

    return TextTheme(
      displayMedium: style(34, FontWeight.w800, heading, height: 1.1),
      headlineLarge: style(30, FontWeight.w700, heading, height: 1.15),
      headlineMedium: style(26, FontWeight.w700, heading, height: 1.15),
      headlineSmall: style(21, FontWeight.w700, heading, height: 1.2),
      titleLarge: style(19, FontWeight.w600, heading),
      titleMedium: style(17, FontWeight.w600, heading),
      titleSmall: style(15, FontWeight.w600, heading),
      bodyLarge: style(17, FontWeight.w400, body, height: 1.55),
      bodyMedium: style(15, FontWeight.w400, body, height: 1.5),
      bodySmall: style(13, FontWeight.w400, muted, height: 1.45),
      labelLarge: style(15, FontWeight.w600, heading),
      labelMedium: style(12.5, FontWeight.w500, muted),
      labelSmall: style(11.5, FontWeight.w600, muted, letterSpacing: 0.6),
    );
  }

  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: AppColors.navy,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.ink,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      surfaceContainerHighest: AppColors.cream,
      outline: AppColors.line,
      error: AppColors.danger,
    );
    return _build(
      scheme: scheme,
      background: AppColors.canvas,
      textTheme: _textTheme(
        heading: AppColors.navy,
        body: AppColors.ink,
        muted: AppColors.muted,
      ),
      accent: AppColors.navy,
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.ink,
      secondary: AppColors.gold,
      onSecondary: AppColors.ink,
      surface: AppColors.darkSurface,
      onSurface: AppColors.cream,
      surfaceContainerHighest: AppColors.darkSurfaceHigh,
      outline: AppColors.darkLine,
      error: AppColors.danger,
    );
    return _build(
      scheme: scheme,
      background: AppColors.darkBg,
      textTheme: _textTheme(
        heading: Colors.white,
        body: AppColors.cream,
        muted: AppColors.darkMuted,
      ),
      accent: AppColors.gold,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color background,
    required TextTheme textTheme,
    required Color accent,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    const stadium = StadiumBorder();

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: stadium,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 26),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: sp(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.onSurface, width: 2),
          shape: stadium,
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 26),
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: sp(16),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.gold : AppColors.navy,
          textStyle: TextStyle(
            fontFamily: fontFamily,
            fontSize: sp(14.5),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 18,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface.withValues(alpha: 0.65),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outline, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accent, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: isDark
            ? AppColors.gold.withValues(alpha: 0.2)
            : AppColors.goldSoft,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: sp(12),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? scheme.onSurface
                : scheme.onSurface.withValues(alpha: 0.6),
          );
        }),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 2),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
