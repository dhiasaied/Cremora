import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'palette.dart';

/// Builds Material 3 themes around a single user-selected accent.
abstract final class AppTheme {
  static ThemeData build(Color accent, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
    final scheme = base.copyWith(
      primary: accent,
      onPrimary: CremoraPalette.onColor(accent),
      surface: dark ? CremoraPalette.night : CremoraPalette.cream,
      onSurface: dark ? const Color(0xFFF4EFE8) : CremoraPalette.ink,
      onSurfaceVariant: dark ? const Color(0xFFA9A3B8) : CremoraPalette.inkSoft,
      surfaceContainerLowest: dark ? const Color(0xFF181622) : Colors.white,
      surfaceContainerLow: dark ? CremoraPalette.nightCard : Colors.white,
      surfaceContainer: dark ? const Color(0xFF262233) : CremoraPalette.creamDeep,
      surfaceContainerHigh:
          dark ? const Color(0xFF2E2A3C) : const Color(0xFFEDE2D0),
      outlineVariant: dark ? const Color(0xFF34304A) : const Color(0xFFE6DCCB),
    );

    final body = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData(brightness: brightness).textTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final display = GoogleFonts.fraunces(
      color: scheme.onSurface,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
    );

    final text = body.copyWith(
      displayLarge: display.copyWith(fontSize: 52, height: 1.0),
      displayMedium: display.copyWith(fontSize: 40, height: 1.05),
      displaySmall: display.copyWith(fontSize: 32, height: 1.1),
      headlineMedium: display.copyWith(fontSize: 28, height: 1.15),
      headlineSmall: display.copyWith(fontSize: 24, height: 1.2),
      titleLarge: body.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: body.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelSmall: body.labelSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
        color: scheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: scheme.onSurface,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          shape: const StadiumBorder(),
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.outlineVariant, width: 1.5),
          textStyle: text.titleMedium,
        ),
      ),
      cardTheme: CardTheme(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2E2A3C) : CremoraPalette.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : null,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        inactiveTrackColor: scheme.outlineVariant,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    );
  }
}
