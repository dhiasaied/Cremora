import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'palette.dart';

/// Holds the user-chosen accent colour and brightness, persisted locally.
class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs) {
    final saved = _prefs?.getInt(_kAccent);
    if (saved != null) _accent = Color(saved);
    final mode = _prefs?.getString(_kMode);
    _mode = ThemeMode.values.firstWhere(
      (m) => m.name == mode,
      orElse: () => ThemeMode.light,
    );
  }

  static const _kAccent = 'cremora.accent';
  static const _kMode = 'cremora.mode';

  final SharedPreferences? _prefs;

  Color _accent = CremoraPalette.defaultPreset.color;
  ThemeMode _mode = ThemeMode.light;

  Color get accent => _accent;
  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  /// Name of the preset matching the current accent, or "Custom".
  String get accentName => CremoraPalette.presets
      .firstWhere(
        (p) => p.color.argb == _accent.argb,
        orElse: () => const AccentPreset('Custom', Colors.black, 'Your blend'),
      )
      .name;

  void setAccent(Color color) {
    if (color.argb == _accent.argb) return;
    _accent = color;
    _prefs?.setInt(_kAccent, color.argb);
    notifyListeners();
  }

  void setMode(ThemeMode mode) {
    _mode = mode;
    _prefs?.setString(_kMode, mode.name);
    notifyListeners();
  }

  void toggleDark() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);

  void reset() {
    setAccent(CremoraPalette.defaultPreset.color);
    setMode(ThemeMode.light);
  }
}
