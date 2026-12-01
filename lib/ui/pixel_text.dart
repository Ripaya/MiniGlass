// ignore_for_file: prefer_initializing_formals
import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';

enum PixelFont { tiny, large }

// ---------------------------------------------------------------------------
// Bitmap fonts. Every glyph is authored on a fixed pixel grid; the renderer
// never smooths or scales a glyph, it paints whole [kCell] squares.
// ---------------------------------------------------------------------------

const Map<String, String> _tinyGlyphs = {
  ' ': '000/000/000/000/000',
  'A': '010/101/111/101/101',
  'B': '110/101/110/101/110',
  'C': '011/100/100/100/011',
  'D': '110/101/101/101/110',
  'E': '111/100/110/100/111',
  'F': '111/100/110/100/100',
  'G': '011/100/101/101/011',
  'H': '101/101/111/101/101',
  'I': '111/010/010/010/111',
  'J': '001/001/001/101/010',
  'K': '101/101/110/101/101',
  'L': '100/100/100/100/111',
  'M': '101/111/111/101/101',
  'N': '101/111/111/111/101',
  'O': '010/101/101/101/010',
  'P': '110/101/110/100/100',
  'Q': '010/101/101/111/011',
  'R': '110/101/110/101/101',
  'S': '011/100/010/001/110',
  'T': '111/010/010/010/010',
  'U': '101/101/101/101/111',
  'V': '101/101/101/101/010',
  'W': '101/101/111/111/101',
  'X': '101/101/010/101/101',
  'Y': '101/101/010/010/010',
  'Z': '111/001/010/100/111',
  '0': '111/101/101/101/111',
  '1': '010/110/010/010/111',
  '2': '110/001/010/100/111',
  '3': '110/001/010/001/110',
  '4': '101/101/111/001/001',
  '5': '111/100/110/001/110',
  '6': '011/100/110/101/010',
  '7': '111/001/010/010/010',
  '8': '010/101/010/101/010',
  '9': '010/101/011/001/110',
  ':': '000/010/000/010/000',
  '.': '000/000/000/000/010',
  ',': '000/000/000/010/100',
  '-': '000/000/111/000/000',
  '+': '000/010/111/010/000',
  '/': '001/001/010/100/100',
  '%': '101/001/010/100/101',
  '!': '010/010/010/000/010',
  '?': '110/001/010/000/010',
  "'": '010/010/000/000/000',
  '(': '001/010/010/010/001',
  ')': '100/010/010/010/100',
  '=': '000/111/000/111/000',
  '*': '101/010/111/010/101',
  '<': '001/010/100/010/001',
  '>': '100/010/001/010/100',
  '"': '101/101/000/000/000',
};

const Map<String, String> _largeGlyphs = {
  ' ': '00000/00000/00000/00000/00000/00000/00000',
  'A': '01110/10001/10001/11111/10001/10001/10001',
  'B': '11110/10001/10001/11110/10001/10001/11110',
  'C': '01110/10001/10000/10000/10000/10001/01110',
  'D': '11110/10001/10001/10001/10001/10001/11110',
  'E': '11111/10000/10000/11110/10000/10000/11111',
  'F': '11111/10000/10000/11110/10000/10000/10000',
  'G': '01110/10001/10000/10111/10001/10001/01111',
  'H': '10001/10001/10001/11111/10001/10001/10001',
  'I': '11111/00100/00100/00100/00100/00100/11111',
  'J': '00111/00010/00010/00010/00010/10010/01100',
  'K': '10001/10010/10100/11000/10100/10010/10001',
  'L': '10000/10000/10000/10000/10000/10000/11111',
  'M': '10001/11011/10101/10101/10001/10001/10001',
  'N': '10001/11001/10101/10011/10001/10001/10001',
  'O': '01110/10001/10001/10001/10001/10001/01110',
  'P': '11110/10001/10001/11110/10000/10000/10000',
  'Q': '01110/10001/10001/10001/10101/10010/01101',
  'R': '11110/10001/10001/11110/10100/10010/10001',
  'S': '01111/10000/10000/01110/00001/00001/11110',
  'T': '11111/00100/00100/00100/00100/00100/00100',
  'U': '10001/10001/10001/10001/10001/10001/01110',
  'V': '10001/10001/10001/10001/10001/01010/00100',
  'W': '10001/10001/10001/10101/10101/11011/10001',
  'X': '10001/10001/01010/00100/01010/10001/10001',
  'Y': '10001/10001/01010/00100/00100/00100/00100',
  'Z': '11111/00001/00010/00100/01000/10000/11111',
  '0': '01110/10001/10011/10101/11001/10001/01110',
  '1': '00100/01100/00100/00100/00100/00100/01110',
  '2': '01110/10001/00001/00010/00100/01000/11111',
  '3': '11110/00001/00001/01110/00001/00001/11110',
  '4': '00010/00110/01010/10010/11111/00010/00010',
  '5': '11111/10000/11110/00001/00001/10001/01110',
  '6': '01110/10000/10000/11110/10001/10001/01110',
  '7': '11111/00001/00010/00100/01000/01000/01000',
  '8': '01110/10001/10001/01110/10001/10001/01110',
  '9': '01110/10001/10001/01111/00001/00001/01110',
  ':': '00000/00100/00100/00000/00100/00100/00000',
  '.': '00000/00000/00000/00000/00000/00110/00110',
  '-': '00000/00000/00000/11111/00000/00000/00000',
  '+': '00000/00100/00100/11111/00100/00100/00000',
  '/': '00001/00010/00010/00100/01000/01000/10000',
  '!': '00100/00100/00100/00100/00100/00000/00100',
  '?': '01110/10001/00001/00010/00100/00000/00100',
  "'": '00100/00100/00000/00000/00000/00000/00000',
  '=': '00000/00000/11111/00000/11111/00000/00000',
  '*': '10101/01110/11111/01110/10101/00000/00000',
};

class _FontSpec {
  const _FontSpec(this.width, this.height, this.rows, this.defaultTracking);
  final int width;
  final int height;
  final Map<String, String> rows;
  final int defaultTracking;
}

const _fonts = {
  PixelFont.tiny: _FontSpec(3, 5, _tinyGlyphs, 1),
  PixelFont.large: _FontSpec(5, 7, _largeGlyphs, 1),
};

final Map<String, List<String>> _glyphCache = {};

List<String> _glyph(PixelFont font, String char) {
  final key = '${font.index}:$char';
  final cached = _glyphCache[key];
  if (cached != null) return cached;
  final spec = _fonts[font]!;
  final raw = spec.rows[char] ?? spec.rows['?']!;
  final rows = raw.split('/');
  _glyphCache[key] = rows;
  return rows;
}

class PixelText extends LeafRenderObjectWidget {
  const PixelText(
    this.text, {
    super.key,
    required this.color,
    this.font = PixelFont.tiny,
    this.align = TextAlign.left,
    this.letterSpacing,
    this.lineSpacing = 2,
    this.shadowColor,
    this.shadowOffset = const Offset(1, 1),
    this.maxLines,
  });

  final String text;
  final Color color;
  final PixelFont font;
  final TextAlign align;
  final int? letterSpacing;
  final int lineSpacing;
  final Color? shadowColor;
  final Offset shadowOffset;
  final int? maxLines;

  @override
  RenderPixelText createRenderObject(BuildContext context) {
    return RenderPixelText(
      text: text,
      color: color,
      font: font,
      align: align,
      letterSpacing: letterSpacing,
      lineSpacing: lineSpacing,
      shadowColor: shadowColor,
      shadowOffset: shadowOffset,
      maxLines: maxLines,
    );
  }

  @override
  void updateRenderObject(BuildContext context, RenderPixelText renderObject) {
    renderObject
      ..text = text
      ..color = color
      ..font = font
      ..align = align
      ..letterSpacing = letterSpacing
      ..lineSpacing = lineSpacing
      ..shadowColor = shadowColor
      ..shadowOffset = shadowOffset
      ..maxLines = maxLines;
  }
}

class RenderPixelText extends RenderBox {
  RenderPixelText({
    required String text,
    required Color color,
    required PixelFont font,
    TextAlign align = TextAlign.left,
    int? letterSpacing,
    int lineSpacing = 2,
    Color? shadowColor,
    Offset shadowOffset = const Offset(1, 1),
    int? maxLines,
  })  : _text = text,
        _color = color,
        _font = font,
        _align = align,
        _letterSpacing = letterSpacing,
        _lineSpacing = lineSpacing,
        _shadowColor = shadowColor,
        _shadowOffset = shadowOffset,
        _maxLines = maxLines;

  String _text;
  Color _color;
  PixelFont _font;
  TextAlign _align;
  int? _letterSpacing;
  int _lineSpacing;
  Color? _shadowColor;
  Offset _shadowOffset;
  int? _maxLines;

  String get text => _text;
  set text(String value) {
    if (_text == value) return;
    _text = value;
    _invalidateLayout();
  }

  Color get color => _color;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  PixelFont get font => _font;
  set font(PixelFont value) {
    if (_font == value) return;
    _font = value;
    _invalidateLayout();
  }

  TextAlign get align => _align;
  set align(TextAlign value) {
    if (_align == value) return;
    _align = value;
    markNeedsPaint();
  }

  int? get letterSpacing => _letterSpacing;
  set letterSpacing(int? value) {
    if (_letterSpacing == value) return;
    _letterSpacing = value;
    _invalidateLayout();
  }

  int get lineSpacing => _lineSpacing;
  set lineSpacing(int value) {
    if (_lineSpacing == value) return;
    _lineSpacing = value;
    _invalidateLayout();
  }

  Color? get shadowColor => _shadowColor;
  set shadowColor(Color? value) {
    if (_shadowColor == value) return;
    _shadowColor = value;
    markNeedsPaint();
  }

  Offset get shadowOffset => _shadowOffset;
  set shadowOffset(Offset value) {
    if (_shadowOffset == value) return;
    _shadowOffset = value;
    markNeedsPaint();
  }

  int? get maxLines => _maxLines;
  set maxLines(int? value) {
    if (_maxLines == value) return;
    _maxLines = value;
    _invalidateLayout();
  }

  void _invalidateLayout() {
    _lines = null;
    markNeedsLayout();
  }

  List<_PixelLine>? _lines;
  int _lastMaxCells = -1;

  int get _tracking => _letterSpacing ?? _fonts[_font]!.defaultTracking;

  int _charAdvance() => _fonts[_font]!.width + _tracking;

  int _wordWidth(String word) {
    if (word.isEmpty) return 0;
    return word.length * _charAdvance() - _tracking;
  }

  String _normalized(String s) => s.toUpperCase();

  void _layoutLines(int maxCells) {
    if (_lines != null && _lastMaxCells == maxCells) return;
    _lastMaxCells = maxCells;
    final normalized = _normalized(_text);
    final result = <_PixelLine>[];
    final paragraph = normalized.split('\n');
    for (final p in paragraph) {
      if (p.isEmpty) {
        result.add(const _PixelLine('', 0));
        continue;
      }
      final words = p.split(' ');
      var current = '';
      var currentWidth = 0;
      for (var wIndex = 0; wIndex < words.length; wIndex++) {
        var word = words[wIndex];
        if (word.isEmpty) continue;
        final wordWidth = _wordWidth(word);
        final spaceWidth = _charAdvance();
        if (maxCells > 0 && wordWidth > maxCells) {
          // Hard-break a word that cannot fit on a fresh line.
          if (current.isNotEmpty) {
            result.add(_PixelLine(current, currentWidth));
            current = '';
            currentWidth = 0;
          }
          while (word.length > 1 && _wordWidth(word) > maxCells) {
            var cut = maxCells ~/ _charAdvance();
            if (cut < 1) cut = 1;
            final head = word.substring(0, cut);
            result.add(_PixelLine(head, _wordWidth(head)));
            word = word.substring(cut);
          }
          current = word;
          currentWidth = _wordWidth(word);
          continue;
        }
        final extra = current.isEmpty ? 0 : spaceWidth;
        if (maxCells > 0 && current.isNotEmpty && currentWidth + extra + wordWidth > maxCells) {
          result.add(_PixelLine(current, currentWidth));
          current = word;
          currentWidth = wordWidth;
        } else {
          if (current.isNotEmpty) {
            current += ' ';
            currentWidth += spaceWidth;
          }
          current += word;
          currentWidth += wordWidth;
        }
      }
      result.add(_PixelLine(current, currentWidth));
      if (_maxLines != null && result.length >= _maxLines!) break;
    }
    if (_maxLines != null && result.length > _maxLines!) {
      result.removeRange(_maxLines!, result.length);
    }
    _lines = result;
    if (_lines!.isEmpty) _lines = [const _PixelLine('', 0)];
  }

  @override
  void performLayout() {
    final maxWidth = constraints.hasBoundedWidth ? constraints.maxWidth : double.infinity;
    final maxCells = maxWidth.isFinite ? maxWidth ~/ kCell : -1;
    _layoutLines(maxCells);
    final spec = _fonts[_font]!;
    var widest = 0;
    for (final line in _lines!) {
      if (line.width > widest) widest = line.width;
    }
    final lines = _lines!.length;
    final widthCells = maxWidth.isFinite ? (constraints.maxWidth / kCell).ceil() : widest;
    final naturalWidth = widthCells * kCell;
    final height = (lines * spec.height + (lines - 1) * _lineSpacing) * kCell;
    size = constraints.constrain(Size(naturalWidth, height));
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var widest = 0;
    for (final word in _normalized(_text).split(RegExp(r'[\s\n]+'))) {
      final w = _wordWidth(word);
      if (w > widest) widest = w;
    }
    return max(_charAdvance(), widest) * kCell;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var widest = 0;
    for (final p in _normalized(_text).split('\n')) {
      final w = _wordWidth(p);
      if (w > widest) widest = w;
    }
    return max(_charAdvance(), widest) * kCell;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    return _intrinsicHeightFor(width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _intrinsicHeightFor(width);
  }

  double _intrinsicHeightFor(double width) {
    final maxCells = width.isFinite ? width ~/ kCell : -1;
    final saved = _lines;
    final savedMax = _lastMaxCells;
    _lines = null;
    _layoutLines(maxCells);
    final lines = _lines!.length;
    final h = (lines * _fonts[_font]!.height + (lines - 1) * _lineSpacing) * kCell;
    _lines = saved;
    _lastMaxCells = savedMax;
    return h;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final spec = _fonts[_font]!;
    final canvas = context.canvas;
    final paint = Paint()..isAntiAlias = false;
    final lineHeight = spec.height + _lineSpacing;
    final lines = _lines ?? const <_PixelLine>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final yCells = i * lineHeight;
      var xCells = 0;
      final availableCells = size.width ~/ kCell;
      if (_align == TextAlign.center) {
        xCells = ((availableCells - line.width) / 2).floor();
      } else if (_align == TextAlign.right) {
        xCells = availableCells - line.width;
      }
      if (xCells < 0) xCells = 0;
      if (_shadowColor != null) {
        paint.color = _shadowColor!;
        _paintLine(
          canvas,
          line.text,
          offset.dx + (xCells + _shadowOffset.dx) * kCell,
          offset.dy + (yCells + _shadowOffset.dy) * kCell,
          paint,
        );
      }
      paint.color = _color;
      _paintLine(
        canvas,
        line.text,
        offset.dx + xCells * kCell,
        offset.dy + yCells * kCell,
        paint,
      );
    }
  }

  void _paintLine(Canvas canvas, String line, double x, double y, Paint paint) {
    final spec = _fonts[_font]!;
    var cursor = x;
    for (var c = 0; c < line.length; c++) {
      final glyph = _glyph(_font, line[c]);
      for (var row = 0; row < spec.height; row++) {
        final bits = glyph[row];
        var col = 0;
        while (col < spec.width) {
          if (bits[col] == '1') {
            final start = col;
            while (col < spec.width && bits[col] == '1') {
              col++;
            }
            canvas.drawRect(
              Rect.fromLTWH(
                cursor + start * kCell,
                y + row * kCell,
                (col - start) * kCell,
                kCell,
              ),
              paint,
            );
          } else {
            col++;
          }
        }
      }
      cursor += _charAdvance() * kCell;
    }
  }

  @override
  bool hitTestSelf(Offset position) => false;
}

class _PixelLine {
  const _PixelLine(this.text, this.width);
  final String text;
  final int width;
}
