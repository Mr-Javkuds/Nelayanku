import 'package:material_ui/material_ui.dart';

import 'huruf.dart';
import 'warna.dart';

/// Tema terang NelayanKU. Mode gelap ditunda, jadi hanya ada satu tema.
///
/// Pakai di `MaterialApp(theme: temaTerang())`.
ThemeData temaTerang() {
  const skemaWarna = ColorScheme(
    brightness: Brightness.light,
    primary: Warna.primary,
    onPrimary: Warna.onPrimary,
    primaryContainer: Warna.primaryContainer,
    onPrimaryContainer: Warna.onPrimaryContainer,
    secondary: Warna.secondary,
    onSecondary: Warna.onSecondary,
    secondaryContainer: Warna.secondaryContainer,
    onSecondaryContainer: Warna.onSecondaryContainer,
    tertiary: Warna.tertiary,
    onTertiary: Warna.onTertiary,
    tertiaryContainer: Warna.tertiaryContainer,
    onTertiaryContainer: Warna.onTertiaryContainer,
    error: Warna.error,
    onError: Warna.onError,
    errorContainer: Warna.errorContainer,
    onErrorContainer: Warna.onErrorContainer,
    surface: Warna.surface,
    onSurface: Warna.onSurface,
    surfaceDim: Warna.surfaceDim,
    surfaceBright: Warna.surfaceBright,
    surfaceContainerLowest: Warna.surfaceContainerLowest,
    surfaceContainerLow: Warna.surfaceContainerLow,
    surfaceContainer: Warna.surfaceContainer,
    surfaceContainerHigh: Warna.surfaceContainerHigh,
    surfaceContainerHighest: Warna.surfaceContainerHighest,
    onSurfaceVariant: Warna.onSurfaceVariant,
    outline: Warna.outline,
    outlineVariant: Warna.outlineVariant,
    inverseSurface: Warna.inverseSurface,
    onInverseSurface: Warna.inverseOnSurface,
    inversePrimary: Warna.inversePrimary,
  );

  return ThemeData(
    colorScheme: skemaWarna,
    scaffoldBackgroundColor: Warna.background,
    fontFamily: Huruf.bodyLg.fontFamily,
    textTheme: const TextTheme(
      displayLarge: Huruf.displayLg,
      displayMedium: Huruf.displayLgMobile,
      displaySmall: Huruf.displayLgMobile,
      headlineLarge: Huruf.headlineLg,
      headlineMedium: Huruf.headlineLg,
      headlineSmall: Huruf.headlineMd,
      titleLarge: Huruf.headlineMd,
      titleMedium: Huruf.titleMd,
      titleSmall: Huruf.labelLg,
      bodyLarge: Huruf.bodyLg,
      bodyMedium: Huruf.bodyMd,
      bodySmall: Huruf.bodySm,
      labelLarge: Huruf.labelLg,
      labelMedium: Huruf.labelSm,
      labelSmall: Huruf.labelSm,
    ),
  );
}
