import 'package:flutter/material.dart';

import '../state/models.dart';

/// One global art pixel. Every shape, border, icon and glyph in the app is
/// built from this exact unit. Nothing is ever scaled independently.
const double kCell = 4.0;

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

  static const _monoDark = PixelPalette(
    isDark: true,
    bg: Color(0xFF000000),
    bgPattern: Color(0xFF0C0C0C),
    panel: Color(0xFF070707),
    panelAlt: Color(0xFF151515),
    outline: Color(0xFF3B3B3B),
    outlineDim: Color(0xFF212121),
    text: Color(0xFFF4F4F4),
    textDim: Color(0xFF9A9A9A),
    textFaint: Color(0xFF565656),
    accent: Color(0xFFFFFFFF),
    accentInk: Color(0xFF000000),
    accentDim: Color(0xFF777777),
    highlight: Color(0xFFFFFFFF),
    sand: Color(0xFFF1F1F1),
    sandAlt: Color(0xFFB7B7B7),
    frame: Color(0xFFC6C6C6),
    frameHighlight: Color(0xFFFFFFFF),
    frameShadow: Color(0xFF555555),
    glass: Color(0xFF696969),
    glassShine: Color(0xFFD8D8D8),
    danger: Color(0xFFFFFFFF),
    shadow: Color(0xFF000000),
  );

  static const _monoDarkNoOled = PixelPalette(
    isDark: true,
    bg: Color(0xFF0D0D0D),
    bgPattern: Color(0xFF191919),
    panel: Color(0xFF121212),
    panelAlt: Color(0xFF1F1F1F),
    outline: Color(0xFF4A4A4A),
    outlineDim: Color(0xFF2D2D2D),
    text: Color(0xFFF4F4F4),
    textDim: Color(0xFFA2A2A2),
    textFaint: Color(0xFF616161),
    accent: Color(0xFFFFFFFF),
    accentInk: Color(0xFF000000),
    accentDim: Color(0xFF828282),
    highlight: Color(0xFFFFFFFF),
    sand: Color(0xFFF1F1F1),
    sandAlt: Color(0xFFB7B7B7),
    frame: Color(0xFFC6C6C6),
    frameHighlight: Color(0xFFFFFFFF),
    frameShadow: Color(0xFF555555),
    glass: Color(0xFF696969),
    glassShine: Color(0xFFD8D8D8),
    danger: Color(0xFFFFFFFF),
    shadow: Color(0xFF000000),
  );

  static const _monoLight = PixelPalette(
    isDark: false,
    bg: Color(0xFFF2F2F2),
    bgPattern: Color(0xFFE4E4E4),
    panel: Color(0xFFFFFFFF),
    panelAlt: Color(0xFFE7E7E7),
    outline: Color(0xFF171717),
    outlineDim: Color(0xFFC6C6C6),
    text: Color(0xFF0A0A0A),
    textDim: Color(0xFF565656),
    textFaint: Color(0xFF8E8E8E),
    accent: Color(0xFF0A0A0A),
    accentInk: Color(0xFFFFFFFF),
    accentDim: Color(0xFF6E6E6E),
    highlight: Color(0xFF000000),
    sand: Color(0xFF101010),
    sandAlt: Color(0xFF454545),
    frame: Color(0xFF1C1C1C),
    frameHighlight: Color(0xFF000000),
    frameShadow: Color(0xFF737373),
    glass: Color(0xFF9C9C9C),
    glassShine: Color(0xFF4A4A4A),
    danger: Color(0xFF000000),
    shadow: Color(0xFFC4C4C4),
  );

  static const _nothingDark = PixelPalette(
    isDark: true,
    bg: Color(0xFF000000),
    bgPattern: Color(0xFF0B0700),
    panel: Color(0xFF070500),
    panelAlt: Color(0xFF171100),
    outline: Color(0xFF3E3000),
    outlineDim: Color(0xFF251D00),
    text: Color(0xFFFFD400),
    textDim: Color(0xFFAE9000),
    textFaint: Color(0xFF625000),
    accent: Color(0xFFE00000),
    accentInk: Color(0xFF000000),
    accentDim: Color(0xFF7A0000),
    highlight: Color(0xFFFFD400),
    sand: Color(0xFFE00000),
    sandAlt: Color(0xFF8E0000),
    frame: Color(0xFFFFD400),
    frameHighlight: Color(0xFFFFF08A),
    frameShadow: Color(0xFF7A6400),
    glass: Color(0xFF6A5500),
    glassShine: Color(0xFFFFE85A),
    danger: Color(0xFFE00000),
    shadow: Color(0xFF170000),
  );

  static const _nothingLight = PixelPalette(
    isDark: false,
    bg: Color(0xFFFFD400),
    bgPattern: Color(0xFFF2C600),
    panel: Color(0xFFFFE14D),
    panelAlt: Color(0xFFF5CB12),
    outline: Color(0xFF111111),
    outlineDim: Color(0xFFA88800),
    text: Color(0xFF111111),
    textDim: Color(0xFF393000),
    textFaint: Color(0xFF6B5900),
    accent: Color(0xFFD40000),
    accentInk: Color(0xFFFFD400),
    accentDim: Color(0xFF8C6B00),
    highlight: Color(0xFF000000),
    sand: Color(0xFFD40000),
    sandAlt: Color(0xFF7A0000),
    frame: Color(0xFF171717),
    frameHighlight: Color(0xFF000000),
    frameShadow: Color(0xFF5B4A00),
    glass: Color(0xFF8C6B00),
    glassShine: Color(0xFF000000),
    danger: Color(0xFFD40000),
    shadow: Color(0xFFB38F00),
  );

  static PixelPalette resolve(AppSettings settings, Brightness brightness) {
    final dark = settings.themeMode == AppThemeMode.dark ||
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
