// Original code, not ported from D3: light and dark themes for D3 Gallery.

import 'package:material_ui/material_ui.dart';

/// Builds the editorial light [ThemeData] for the D3 Gallery app.
ThemeData buildGalleryLightTheme() {
  const seed = Color(0xFFD94E2A);
  final scheme = ColorScheme.fromSeed(seedColor: seed).copyWith(
    surface: const Color(0xFFF8F9FB),
    surfaceContainerLowest: const Color(0xFFFFFFFF),
    surfaceContainerLow: const Color(0xFFF3F5F8),
    surfaceContainer: const Color(0xFFECEFF4),
    surfaceContainerHigh: const Color(0xFFE5E9F0),
    outlineVariant: const Color(0xFFDCE2EB),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainerLowest,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
  );
}

/// Builds the editorial dark [ThemeData] for the D3 Gallery app.
ThemeData buildGalleryDarkTheme() {
  const seed = Color(0xFFF26D4B);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ).copyWith(
        surface: const Color(0xFF0F131A),
        surfaceContainerLowest: const Color(0xFF151A24),
        surfaceContainerLow: const Color(0xFF1A202C),
        surfaceContainer: const Color(0xFF202736),
        surfaceContainerHigh: const Color(0xFF283142),
        outlineVariant: const Color(0xFF2E384B),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainerLowest,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 1,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
  );
}
