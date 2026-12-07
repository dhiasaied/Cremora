import 'package:flutter/material.dart';

/// A named brand accent the user can pick in the Theme Studio.
class AccentPreset {
  const AccentPreset(this.name, this.color, this.mood);

  final String name;
  final Color color;
  final String mood;
}

/// Cremora's signature palette. The accent is user-selectable; the neutrals
/// (cream, ink) give every accent the same premium, gelateria feel.
abstract final class CremoraPalette {
  static const cream = Color(0xFFFBF6EE);
  static const creamDeep = Color(0xFFF3EADB);
  static const ink = Color(0xFF1C1830);
  static const inkSoft = Color(0xFF6E6880);
  static const night = Color(0xFF14121D);
  static const nightCard = Color(0xFF1F1C2B);
  static const success = Color(0xFF2FA86B);

  static const presets = <AccentPreset>[
    AccentPreset('Royal Cobalt', Color(0xFF2F45FF), 'Bold & electric'),
    AccentPreset('Pistachio', Color(0xFF5E8C3A), 'Fresh & nutty'),
    AccentPreset('Raspberry', Color(0xFFD6336C), 'Sweet & vivid'),
    AccentPreset('Espresso', Color(0xFF6B4226), 'Rich & roasted'),
    AccentPreset('Mango Sorbet', Color(0xFFEC7A08), 'Sunny & bright'),
    AccentPreset('Blue Lagoon', Color(0xFF0C7FA3), 'Cool & calm'),
    AccentPreset('Ube Velvet', Color(0xFF7A3FD1), 'Dreamy & luxe'),
    AccentPreset('Black Sesame', Color(0xFF2B2A33), 'Minimal & sleek'),
  ];

  static AccentPreset get defaultPreset => presets.first;

  /// Readable foreground for a given accent.
  static Color onColor(Color c) =>
      ThemeData.estimateBrightnessForColor(c) == Brightness.dark
          ? Colors.white
          : ink;
}

/// Stable 32-bit ARGB key for comparing / persisting colours.
extension ColorArgb on Color {
  // ignore: deprecated_member_use
  int get argb => value;
}
