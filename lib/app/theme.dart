import 'package:flutter/material.dart';

import '../state/models.dart';

/// One global art pixel. Every shape, border, icon and glyph in the app is
/// built from this exact unit. Nothing is ever scaled independently.
const double kCell = 4.0;

/// 16-bit console colour depth: five bits per channel. Values are expanded
/// back to eight bits so Flutter paints the exact console level instead of a
/// smoothly interpolated one.
int _q5(int value) {
  final level = (value.clamp(0, 255) * 31 / 255).round();
  return (level << 3) | (level >> 2);
}

Color _rgb15(int r, int g, int b) =>
    Color.fromARGB(255, _q5(r), _q5(g), _q5(b));

/// A grey from the 32-step 16-bit ramp. Most themes deliberately reuse a
/// small subset of these levels so shading bands and dithers like a sprite.
Color _gray15(int level) {
  final q = level.clamp(0, 31);
  final v = (q << 3) | (q >> 2);
  return Color.fromARGB(255, v, v, v);
}

const List<int> _bayer4 = <int>[
  0, 8, 2, 10, //
  12, 4, 14, 6, //
  3, 11, 1, 9, //
  15, 7, 13, 5, //
];

/// Ordered 4x4 dithering. Returns true when the secondary colour should be
/// used for the cell at [x], [y] to approximate [amount] (0..1).
bool pixelDither(int x, int y, double amount) {
  if (amount <= 0) return false;
  if (amount >= 1) return true;
  final threshold = (_bayer4[(y & 3) * 4 + (x & 3)] + 0.5) / 16.0;
  return amount > threshold;
}

class PixelPalette extends ThemeExtension<PixelPalette> {
  const PixelPalette({
    required this.isDark,
    required this.bg,
    required this.bgPattern,
    required this.panel,
    required this.panelAlt,
    required this.outline,
    required this.outlineDim,
    required this.text,
    required this.textDim,
    required this.textFaint,
    required this.accent,
    required this.accentInk,
    required this.accentDim,
    required this.highlight,
    required this.sand,
    required this.sandAlt,
    required this.frame,
    required this.frameHighlight,
    required this.frameShadow,
    required this.glass,
    required this.glassShine,
    required this.danger,
    required this.shadow,
  });

  final bool isDark;
  final Color bg;
  final Color bgPattern;
  final Color panel;
  final Color panelAlt;
  final Color outline;
  final Color outlineDim;
  final Color text;
  final Color textDim;
  final Color textFaint;
  final Color accent;
  final Color accentInk;
  final Color accentDim;
  final Color highlight;
  final Color sand;
  final Color sandAlt;
  final Color frame;
  final Color frameHighlight;
  final Color frameShadow;
  final Color glass;
  final Color glassShine;
  final Color danger;
  final Color shadow;

  static final _monoDark = PixelPalette(
    isDark: true,
    bg: _gray15(0),
    bgPattern: _gray15(1),
    panel: _gray15(1),
    panelAlt: _gray15(2),
    outline: _gray15(7),
    outlineDim: _gray15(4),
    text: _gray15(30),
    textDim: _gray15(19),
    textFaint: _gray15(10),
    accent: _gray15(31),
    accentInk: _gray15(0),
    accentDim: _gray15(15),
    highlight: _gray15(31),
    sand: _gray15(30),
    sandAlt: _gray15(22),
    frame: _gray15(25),
    frameHighlight: _gray15(31),
    frameShadow: _gray15(10),
    glass: _gray15(13),
    glassShine: _gray15(27),
    danger: _gray15(31),
    shadow: _gray15(0),
  );

  static final _monoDarkNoOled = PixelPalette(
    isDark: true,
    bg: _gray15(1),
    bgPattern: _gray15(2),
    panel: _gray15(2),
    panelAlt: _gray15(3),
    outline: _gray15(8),
    outlineDim: _gray15(5),
    text: _gray15(30),
    textDim: _gray15(20),
    textFaint: _gray15(11),
    accent: _gray15(31),
    accentInk: _gray15(0),
    accentDim: _gray15(16),
    highlight: _gray15(31),
    sand: _gray15(30),
    sandAlt: _gray15(22),
    frame: _gray15(25),
    frameHighlight: _gray15(31),
    frameShadow: _gray15(11),
    glass: _gray15(14),
    glassShine: _gray15(27),
    danger: _gray15(31),
    shadow: _gray15(0),
  );

  static final _monoLight = PixelPalette(
    isDark: false,
    bg: _gray15(30),
    bgPattern: _gray15(28),
    panel: _gray15(31),
    panelAlt: _gray15(27),
    outline: _gray15(2),
    outlineDim: _gray15(24),
    text: _gray15(1),
    textDim: _gray15(10),
    textFaint: _gray15(16),
    accent: _gray15(1),
    accentInk: _gray15(31),
    accentDim: _gray15(13),
    highlight: _gray15(0),
    sand: _gray15(2),
    sandAlt: _gray15(8),
    frame: _gray15(3),
    frameHighlight: _gray15(0),
    frameShadow: _gray15(18),
    glass: _gray15(17),
    glassShine: _gray15(6),
    danger: _gray15(0),
    shadow: _gray15(25),
  );

  static final _nothingDark = PixelPalette(
    isDark: true,
    bg: _rgb15(0, 0, 0),
    bgPattern: _rgb15(11, 7, 0),
    panel: _rgb15(7, 5, 0),
    panelAlt: _rgb15(23, 17, 0),
    outline: _rgb15(62, 48, 0),
    outlineDim: _rgb15(37, 29, 0),
    text: _rgb15(255, 212, 0),
    textDim: _rgb15(174, 144, 0),
    textFaint: _rgb15(98, 80, 0),
    accent: _rgb15(224, 0, 0),
    accentInk: _rgb15(0, 0, 0),
    accentDim: _rgb15(122, 0, 0),
    highlight: _rgb15(255, 212, 0),
    sand: _rgb15(224, 0, 0),
    sandAlt: _rgb15(142, 0, 0),
    frame: _rgb15(255, 212, 0),
    frameHighlight: _rgb15(255, 240, 138),
    frameShadow: _rgb15(122, 100, 0),
    glass: _rgb15(106, 85, 0),
    glassShine: _rgb15(255, 232, 90),
    danger: _rgb15(224, 0, 0),
    shadow: _rgb15(23, 0, 0),
  );

  static final _nothingLight = PixelPalette(
    isDark: false,
    bg: _rgb15(255, 212, 0),
    bgPattern: _rgb15(242, 198, 0),
    panel: _rgb15(255, 225, 77),
    panelAlt: _rgb15(245, 203, 18),
    outline: _rgb15(17, 17, 17),
    outlineDim: _rgb15(168, 136, 0),
    text: _rgb15(17, 17, 17),
    textDim: _rgb15(57, 48, 0),
    textFaint: _rgb15(107, 89, 0),
    accent: _rgb15(212, 0, 0),
    accentInk: _rgb15(255, 212, 0),
    accentDim: _rgb15(140, 107, 0),
    highlight: _rgb15(0, 0, 0),
    sand: _rgb15(212, 0, 0),
    sandAlt: _rgb15(122, 0, 0),
    frame: _rgb15(23, 23, 23),
    frameHighlight: _rgb15(0, 0, 0),
    frameShadow: _rgb15(91, 74, 0),
    glass: _rgb15(140, 107, 0),
    glassShine: _rgb15(0, 0, 0),
    danger: _rgb15(212, 0, 0),
    shadow: _rgb15(179, 143, 0),
  );

  static PixelPalette resolve(AppSettings settings, Brightness brightness) {
    final dark =
        settings.themeMode == AppThemeMode.dark ||
        (settings.themeMode == AppThemeMode.system &&
            brightness == Brightness.dark);
    if (settings.palette == PaletteStyle.nothing) {
      return dark ? _nothingDark : _nothingLight;
    }
    if (dark) {
      return settings.oledDark ? _monoDark : _monoDarkNoOled;
    }
    return _monoLight;
  }

  @override
  PixelPalette copyWith() => this;

  @override
  PixelPalette lerp(ThemeExtension<PixelPalette>? other, double t) {
    if (other is! PixelPalette) return this;
    return t < 0.5 ? this : other;
  }
}

class AppTheme {
  static ThemeData build(PixelPalette p) {
    final brightness = p.isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.accentInk,
      secondary: p.highlight,
      onSecondary: p.bg,
      error: p.danger,
      onError: p.bg,
      surface: p.panel,
      onSurface: p.text,
      surfaceContainerHighest: p.panelAlt,
      onSurfaceVariant: p.textDim,
      outline: p.outline,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      splashFactory: NoSplash.splashFactory,
      extensions: [p],
      visualDensity: VisualDensity.standard,
    );
  }
}

extension PaletteContext on BuildContext {
  PixelPalette get palette => Theme.of(this).extension<PixelPalette>()!;
}
