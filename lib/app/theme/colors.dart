import 'package:flutter/material.dart';

/// One of the 16 selectable accent tones from the Settings → Внешний вид grid.
class AccentSwatch {
  const AccentSwatch({
    required this.id,
    required this.name,
    required this.color,
  });

  final String id;
  final String name;
  final Color color;

  String get hex =>
      '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

class AccentPalette {
  static const roseDeep = AccentSwatch(
    id: 'rose_deep',
    name: 'Rose Deep',
    color: Color(0xFFD01975),
  );
  static const crimson = AccentSwatch(
    id: 'crimson',
    name: 'Crimson',
    color: Color(0xFFEC1E48),
  );
  static const sunset = AccentSwatch(
    id: 'sunset',
    name: 'Sunset',
    color: Color(0xFFFF6854),
  );
  static const amber = AccentSwatch(
    id: 'amber',
    name: 'Amber',
    color: Color(0xFFFF8035),
  );
  static const copper = AccentSwatch(
    id: 'copper',
    name: 'Copper',
    color: Color(0xFFD8804B),
  );
  static const lime = AccentSwatch(
    id: 'lime',
    name: 'Lime',
    color: Color(0xFFA6E734),
  );
  static const mint = AccentSwatch(
    id: 'mint',
    name: 'Mint',
    color: Color(0xFF6AE8AA),
  );
  static const emerald = AccentSwatch(
    id: 'emerald',
    name: 'Emerald',
    color: Color(0xFF2DD4A4),
  );
  static const tiffany = AccentSwatch(
    id: 'tiffany',
    name: 'Tiffany',
    color: Color(0xFF0AB8B5),
  );
  static const cyan = AccentSwatch(
    id: 'cyan',
    name: 'Cyan',
    color: Color(0xFF36D2E0),
  );
  static const ice = AccentSwatch(
    id: 'ice',
    name: 'Ice',
    color: Color(0xFFB0E6FF),
  );
  static const ocean = AccentSwatch(
    id: 'ocean',
    name: 'Ocean',
    color: Color(0xFF5687FF),
  );
  static const violet = AccentSwatch(
    id: 'violet',
    name: 'Violet',
    color: Color(0xFF9B6CFF),
  );
  static const magenta = AccentSwatch(
    id: 'magenta',
    name: 'Magenta',
    color: Color(0xFFD946EF),
  );
  static const blush = AccentSwatch(
    id: 'blush',
    name: 'Blush',
    color: Color(0xFFFF80C8),
  );
  static const chrome = AccentSwatch(
    id: 'chrome',
    name: 'Chrome',
    color: Color(0xFFFFFFFF),
  );

  static const all = <AccentSwatch>[
    roseDeep,
    crimson,
    sunset,
    amber,
    copper,
    lime,
    mint,
    emerald,
    tiffany,
    cyan,
    ice,
    ocean,
    violet,
    magenta,
    blush,
    chrome,
  ];

  static AccentSwatch byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => cyan);
}

/// Surfaces and supporting tones.
class AppColors {
  // Dark base
  static const bgDeepest = Color(0xFF050A10);
  static const bgBase = Color(0xFF0A1218);
  static const bgRaised = Color(0xFF0F1A22);
  static const bgPanel = Color(0xFF111E27);
  static const bgPanelHi = Color(0xFF152432);
  static const border = Color(0xFF1B2C39);
  static const borderHi = Color(0xFF243A4A);
  static const dotted = Color(0xFF13202B);

  // Text
  static const textHi = Color(0xFFE8F2F8);
  static const textBase = Color(0xFFC2D2DC);
  static const textMid = Color(0xFF8AA0AE);
  static const textLow = Color(0xFF566876);
  static const textDim = Color(0xFF394A57);

  // Status
  static const success = Color(0xFF2DD4A4);
  static const warn = Color(0xFFFFB347);
  static const danger = Color(0xFFEC4D6A);
}

/// Light variants are computed on the fly using [HSLColor] but also tuned per swatch.
class AppLightColors {
  static const bgDeepest = Color(0xFFF1F4F7);
  static const bgBase = Color(0xFFF7F9FB);
  static const bgRaised = Color(0xFFFFFFFF);
  static const bgPanel = Color(0xFFFFFFFF);
  static const bgPanelHi = Color(0xFFEEF2F6);
  static const border = Color(0xFFD9E1E8);
  static const borderHi = Color(0xFFB6C3CD);
  static const textHi = Color(0xFF0B161D);
  static const textBase = Color(0xFF1F2D38);
  static const textMid = Color(0xFF4D5E6B);
  static const textLow = Color(0xFF7B8A95);
}
