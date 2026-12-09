// Visual identity: deep emerald + warm gold on a soft cream / night base.
import 'package:flutter/material.dart';

class AppColors {
  static const emerald = Color(0xFF0B6B4D);
  static const emeraldDeep = Color(0xFF064436);
  static const emeraldLight = Color(0xFF1E9A72);
  static const gold = Color(0xFFD9AE4F);
  static const goldSoft = Color(0xFFF3E3B6);
  static const cream = Color(0xFFF8F4EA);
  static const night = Color(0xFF0D1815);
  static const nightCard = Color(0xFF16251F);
}

/// Fonts to try for Arabic text. Android ships with a Naskh font on almost
/// every phone; the others are used if present.
const List<String> arabicFontFallback = [
  'Noto Naskh Arabic',
  'Noto Sans Arabic',
  'Amiri',
  'Droid Arabic Naskh',
];

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: AppColors.emerald,
    brightness: brightness,
  );
  final scheme = base.copyWith(
    primary: isDark ? AppColors.emeraldLight : AppColors.emerald,
    secondary: AppColors.gold,
    surface: isDark ? AppColors.night : AppColors.cream,
    surfaceContainerLow: isDark ? AppColors.nightCard : Colors.white,
    surfaceContainerHighest:
        isDark ? const Color(0xFF22362E) : const Color(0xFFEDE6D3),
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
      backgroundColor: isDark ? AppColors.nightCard : Colors.white,
      indicatorColor: isDark
          ? AppColors.emerald.withValues(alpha: 0.5)
          : AppColors.emerald.withValues(alpha: 0.14),
      height: 68,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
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
