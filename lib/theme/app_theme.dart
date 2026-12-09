// Visual identity: deep midnight navy with warm gold — a modern, dark,
// premium look. Dark is the default; a soft ivory light theme is available.
import 'package:flutter/material.dart';

class AppColors {
  static const ink = Color(0xFF0A0F1A); // page background (dark)
  static const panel = Color(0xFF121B2E); // cards (dark)
  static const panelHigh = Color(0xFF1B2740); // raised surfaces (dark)
  static const gold = Color(0xFFE2B861);
  static const goldDeep = Color(0xFF8A6A25); // gold that reads on light paper
  static const goldSoft = Color(0xFFF1DDA8);
  static const jade = Color(0xFF3DBE9C);
  static const paper = Color(0xFFF6F1E4); // page background (light)
  static const textDark = Color(0xFF1B2233);
}

/// Fonts to try for Arabic text. Android ships with a Naskh font on almost
/// every phone; the others are used if present.
const List<String> arabicFontFallback = [
  'Noto Naskh Arabic',
  'Noto Sans Arabic',
  'Amiri',
  'Droid Arabic Naskh',
];

/// Gold that is readable on the current theme (bright on dark, deep on light).
Color accentOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppColors.gold
        : AppColors.goldDeep;

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;

  final scheme = isDark
      ? ColorScheme.dark(
          primary: AppColors.gold,
          onPrimary: AppColors.ink,
          secondary: AppColors.jade,
          onSecondary: AppColors.ink,
          surface: AppColors.ink,
          onSurface: const Color(0xFFEDEFF5),
          onSurfaceVariant: const Color(0xFFA7B2C8),
          surfaceContainerLow: AppColors.panel,
          surfaceContainerHighest: AppColors.panelHigh,
          outlineVariant: AppColors.gold.withValues(alpha: 0.24),
          error: const Color(0xFFFF8A80),
        )
      : ColorScheme.light(
          primary: AppColors.goldDeep,
          onPrimary: Colors.white,
          secondary: const Color(0xFF1E8C73),
          surface: AppColors.paper,
          onSurface: AppColors.textDark,
          onSurfaceVariant: const Color(0xFF5B6275),
          surfaceContainerLow: Colors.white,
          surfaceContainerHighest: const Color(0xFFEDE6D3),
          outlineVariant: AppColors.goldDeep.withValues(alpha: 0.3),
          error: const Color(0xFFC0392B),
        );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.panel : Colors.white,
      indicatorColor: AppColors.gold.withValues(alpha: isDark ? 0.18 : 0.28),
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? (isDark ? AppColors.gold : AppColors.goldDeep)
              : scheme.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? (isDark ? AppColors.gold : AppColors.goldDeep)
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.5)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: scheme.primary,
      thumbColor: scheme.primary,
      inactiveTrackColor: scheme.primary.withValues(alpha: 0.25),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? AppColors.panelHigh : AppColors.textDark,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// Style for Arabic text. [scale] comes from the user's size setting.
TextStyle arabicStyle(
  BuildContext context, {
  double size = 34,
  double scale = 1.0,
  Color? color,
  FontWeight weight = FontWeight.w500,
}) {
  return TextStyle(
    fontSize: size * scale,
    height: 1.9,
    fontWeight: weight,
    color: color ?? Theme.of(context).colorScheme.onSurface,
    fontFamilyFallback: arabicFontFallback,
  );
}
