import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'pixel_text.dart';

// ---------------------------------------------------------------------------
// Sprites
// ---------------------------------------------------------------------------

class PixelSprite {
  const PixelSprite(this.rows);
  final List<String> rows;
  int get columns => rows.isEmpty ? 0 : rows.first.length;
  int get lines => rows.length;
}

class PixelIcons {
  static const hourglass = PixelSprite([
    '111111111',
    '100000001',
    '010000010',
    '001000100',
    '000101000',
    '001000100',
    '010000010',
    '100000001',
    '111111111',
  ]);

  static const stats = PixelSprite([
    '000100000',
    '000100000',
    '010100000',
    '010100000',
    '010100010',
    '010100010',
    '010100010',
    '011111110',
    '000000000',
  ]);

  static const settings = PixelSprite([
    '000000000',
    '111111111',
    '000010000',
    '000000000',
    '111111111',
    '001000000',
    '000000000',
    '111111111',
    '000000000',
  ]);

  static const close = PixelSprite([
    '1100011',
    '0110110',
    '0011100',
    '0001000',
    '0011100',
    '0110110',
    '1100011',
  ]);

  static const check = PixelSprite([
    '0000001',
    '0000011',
    '0000110',
    '1001100',
    '1101000',
    '0110000',
    '0010000',
  ]);

  static const arrowLeft = PixelSprite([
    '0001100',
    '0011000',
    '0110000',
    '1100000',
    '0110000',
    '0011000',
    '0001100',
  ]);

  static const arrowRight = PixelSprite([
    '0011000',
    '0001100',
    '0000110',
    '0000011',
    '0000110',
    '0001100',
    '0011000',
  ]);

  static const arrowDown = PixelSprite([
    '0011000',
    '0011000',
    '0011000',
    '0011000',
    '1111111',
    '0111110',
    '0011100',
  ]);

  static const trash = PixelSprite([
    '0010000',
    '1111111',
    '0000000',
    '0111110',
    '0111110',
    '0111110',
    '0011100',
  ]);

  static const pencil = PixelSprite([
    '0000011',
    '0000111',
    '0001110',
    '0011100',
    '0111000',
    '1110000',
    '1100000',
  ]);

  static const download = PixelSprite([
    '0001000',
    '0001000',
    '1111111',
    '0111110',
    '0011100',
    '0001000',
    '1111111',
  ]);

  static const upload = PixelSprite([
    '1111111',
    '0001000',
    '0011100',
    '0111110',
    '1111111',
    '0001000',
    '0001000',
  ]);

  static const sun = PixelSprite([
    '0001000',
    '1001001',
    '0011100',
    '0111110',
    '0011100',
    '1001001',
    '0001000',
  ]);

  static const moon = PixelSprite([
    '0011100',
    '0110000',
    '1100000',
    '1100000',
    '1100000',
    '0110000',
    '0011100',
  ]);

  static const monitor = PixelSprite([
    '1111111',
    '1000001',
    '1011101',
    '1000001',
    '1111111',
    '0011100',
    '0111110',
  ]);

  static const play = PixelSprite([
    '1000000',
    '1100000',
    '1110000',
    '1111000',
    '1110000',
    '1100000',
    '1000000',
  ]);

  static const pause = PixelSprite([
    '1100110',
    '1100110',
    '1100110',
    '1100110',
    '1100110',
    '1100110',
    '1100110',
  ]);

  static const clock = PixelSprite([
    '0011100',
    '0100010',
    '1001001',
    '1001001',
    '1001101',
    '0100010',
    '0011100',
  ]);

  static const database = PixelSprite([
    '0111110',
    '1100011',
    '0111110',
    '1100011',
    '0111110',
    '1100011',
    '0111110',
  ]);
}

// ---------------------------------------------------------------------------
// Core painting primitives
// ---------------------------------------------------------------------------

const Map<int, List<int>> _cornerSteps = {
  0: [],
  1: [1],
  2: [2, 1],
  3: [3, 2, 1],
  4: [4, 2, 1, 0],
  5: [5, 3, 2, 1, 0],
  6: [6, 4, 2, 1, 1, 0],
  8: [8, 6, 4, 3, 2, 1, 1, 0],
  10: [10, 7, 5, 3, 2, 1, 1, 1, 1, 0],
};

List<int> _stepsFor(int radius) {
  return _cornerSteps[radius] ?? _cornerSteps[4]!;
}

class PixelShapePainter extends CustomPainter {
  PixelShapePainter({
    required this.fill,
    this.border,
    this.shadow,
    this.shadowOffset = const Offset(2, 2),
    this.radiusCells = 2,
    this.borderCells = 1,
    this.dither,
    this.highlight,
    this.cornerAccent,
  });

  final Color fill;
  final Color? border;
  final Color? shadow;
  final Offset shadowOffset;
  final int radiusCells;
  final int borderCells;
  final Color? dither;
  final Color? highlight;
  final Color? cornerAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final cellsX = (size.width / kCell).floor();
    final cellsY = (size.height / kCell).floor();
    if (cellsX <= 0 || cellsY <= 0) return;
    final paint = Paint()..isAntiAlias = false;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final shadowDx = shadowOffset.dx.round();
    final shadowDy = shadowOffset.dy.round();
    if (shadow != null) {
      paint.color = shadow!;
      _drawRows(
        canvas,
        paint,
        left: shadowDx,
        top: shadowDy,
        cellsX: cellsX - shadowDx,
        cellsY: cellsY - shadowDy,
        radius: radiusCells,
        color: shadow!,
      );
    }

    final outerDx = 0;
    final outerDy = 0;
    final int outerW = max<int>(1, cellsX - max<int>(0, shadowDx));
    final int outerH = max<int>(1, cellsY - max<int>(0, shadowDy));
    if (border != null && borderCells > 0) {
      paint.color = border!;
      _drawRows(
        canvas,
        paint,
        left: outerDx,
        top: outerDy,
        cellsX: outerW,
        cellsY: outerH,
        radius: radiusCells,
        color: border!,
      );
      final inset = borderCells;
      final innerW = outerW - inset * 2;
      final innerH = outerH - inset * 2;
      if (innerW > 0 && innerH > 0) {
        final innerRadius = max(0, radiusCells - inset);
        paint.color = fill;
        _drawRows(
          canvas,
          paint,
          left: outerDx + inset,
          top: outerDy + inset,
          cellsX: innerW,
          cellsY: innerH,
          radius: innerRadius,
          color: fill,
        );
        if (dither != null) {
          paint.color = dither!;
          _drawDither(
            canvas,
            paint,
            left: outerDx + inset,
            top: outerDy + inset,
            cellsX: innerW,
            cellsY: innerH,
            radius: innerRadius,
            color: dither!,
          );
        }
        if (highlight != null && innerH > 0) {
          paint.color = highlight!;
          final row = innerH > 2 ? 1 : 0;
          final step = _rowInset(row, innerH, innerRadius);
          if (innerW - step * 2 - 2 > 0) {
            canvas.drawRect(
              Rect.fromLTWH(
                (outerDx + inset + step + 1) * kCell,
                (outerDy + inset + row) * kCell,
                (innerW - step * 2 - 2) * kCell,
                kCell,
              ),
              paint,
            );
          }
        }
        if (cornerAccent != null) {
          paint.color = cornerAccent!;
          final r = min(2, min(innerW, innerH) ~/ 2);
          if (r > 0) {
            final y = outerDy + inset + r;
            final xL = outerDx + inset + r;
            final xR = outerDx + inset + innerW - r - 1;
            canvas.drawRect(
              Rect.fromLTWH(xL * kCell, y * kCell, kCell, kCell),
              paint,
            );
            canvas.drawRect(
              Rect.fromLTWH(xR * kCell, y * kCell, kCell, kCell),
              paint,
            );
          }
        }
      }
    } else {
      paint.color = fill;
      _drawRows(
        canvas,
        paint,
        left: outerDx,
        top: outerDy,
        cellsX: outerW,
        cellsY: outerH,
        radius: radiusCells,
        color: fill,
      );
    }
    canvas.restore();
  }

  int _rowInset(int row, int height, int radius) {
    if (radius <= 0) return 0;
    final r = min(radius, height ~/ 2);
    if (r <= 0) return 0;
    final steps = _stepsFor(r);
    if (row < 0 || row >= height) return 0;
    if (row < r) return steps[min(row, steps.length - 1)];
    if (row >= height - r) {
      final mirrored = height - 1 - row;
      return steps[min(mirrored, steps.length - 1)];
    }
    return 0;
  }

  void _drawRows(
    Canvas canvas,
    Paint paint, {
    required int left,
    required int top,
    required int cellsX,
    required int cellsY,
    required int radius,
    required Color color,
  }) {
    if (cellsX <= 0 || cellsY <= 0) return;
    paint.color = color;
    int? spanStart;
    int? spanWidth;
    int runStart = 0;
    for (var row = 0; row <= cellsY; row++) {
      int? inset;
      if (row < cellsY) {
        inset = _rowInset(row, cellsY, min(radius, cellsY ~/ 2));
      }
      final width = inset == null ? null : cellsX - inset * 2;
      if (row < cellsY &&
          inset != null &&
          width != null &&
          width > 0 &&
          spanStart != null &&
          spanWidth != null &&
          inset == spanStart &&
          width == spanWidth) {
        continue;
      }
      if (spanStart != null && spanWidth != null && row > 0) {
        canvas.drawRect(
          Rect.fromLTWH(
            (left + spanStart) * kCell,
            (top + runStart) * kCell,
            spanWidth * kCell,
            (row - runStart) * kCell,
          ),
          paint,
        );
      }
      if (row < cellsY && inset != null && width != null && width > 0) {
        spanStart = inset;
        spanWidth = width;
        runStart = row;
      } else {
        spanStart = null;
        spanWidth = null;
      }
    }
  }

  void _drawDither(
    Canvas canvas,
    Paint paint, {
    required int left,
    required int top,
    required int cellsX,
    required int cellsY,
    required int radius,
    required Color color,
  }) {
    paint.color = color;
    for (var row = 0; row < cellsY; row++) {
      final inset = _rowInset(row, cellsY, min(radius, cellsY ~/ 2));
      for (var col = inset + 2; col < cellsX - inset - 2; col++) {
        if (pixelDither(col, row, 0.25)) {
          canvas.drawRect(
            Rect.fromLTWH(
              (left + col) * kCell,
              (top + row) * kCell,
              kCell,
              kCell,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant PixelShapePainter old) {
    return old.fill != fill ||
        old.border != border ||
        old.shadow != shadow ||
        old.shadowOffset != shadowOffset ||
        old.radiusCells != radiusCells ||
        old.borderCells != borderCells ||
        old.dither != dither ||
        old.highlight != highlight ||
        old.cornerAccent != cornerAccent;
  }
}

class PixelPanel extends StatelessWidget {
  const PixelPanel({
    super.key,
    required this.child,
    required this.palette,
    this.padding = const EdgeInsets.all(16),
    this.fill,
    this.border,
    this.shadow,
    this.radiusCells = 2,
    this.borderCells = 1,
    this.shadowOffset = const Offset(2, 2),
    this.dither = false,
    this.highlight = true,
    this.cornerAccent,
    this.width,
  });

  final Widget child;
  final PixelPalette palette;
  final EdgeInsets padding;
  final Color? fill;
  final Color? border;
  final Color? shadow;
  final int radiusCells;
  final int borderCells;
  final Offset shadowOffset;
  final bool dither;
  final bool highlight;
  final Color? cornerAccent;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PixelShapePainter(
        fill: fill ?? palette.panel,
        border: border ?? palette.outline,
        shadow: shadow ?? palette.shadow,
        shadowOffset: shadowOffset,
        radiusCells: radiusCells,
        borderCells: borderCells,
        dither: dither ? palette.panelAlt : null,
        highlight: highlight ? palette.outlineDim : null,
        cornerAccent: cornerAccent,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class PixelBackground extends StatelessWidget {
  const PixelBackground({super.key, required this.palette, this.child});
  final PixelPalette palette;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PixelBackgroundPainter(palette), child: child);
  }
}

class _PixelBackgroundPainter extends CustomPainter {
  _PixelBackgroundPainter(this.palette);
  final PixelPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.bg);
    final width = (size.width / kCell).ceil();
    final height = (size.height / kCell).ceil();
    final paint = Paint()..isAntiAlias = false;
    // A sparse 4x4 ordered dither gives the backdrop a 16-bit texture, while
    // deterministic pixel dust keeps it from looking like a flat pattern.
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final h = (x * 37 + y * 91 + x * y * 13) % 389;
        if (pixelDither(x, y, 0.12) || h == 0) {
          paint.color = palette.bgPattern;
          canvas.drawRect(
            Rect.fromLTWH(x * kCell, y * kCell, kCell, kCell),
            paint,
          );
        } else if (h == 17) {
          paint.color = palette.bgPattern;
          canvas.drawRect(
            Rect.fromLTWH(x * kCell, y * kCell, kCell * 2, kCell),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelBackgroundPainter old) =>
      old.palette != palette;
}

class PixelIcon extends StatelessWidget {
  const PixelIcon(
    this.sprite, {
    super.key,
    required this.color,
    this.secondary,
    this.cell = kCell,
  });

  final PixelSprite sprite;
  final Color color;
  final Color? secondary;
  final double cell;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(sprite.columns * cell, sprite.lines * cell),
      painter: _PixelIconPainter(sprite, color, secondary, cell),
    );
  }
}

class _PixelIconPainter extends CustomPainter {
  _PixelIconPainter(this.sprite, this.color, this.secondary, this.cell);
  final PixelSprite sprite;
  final Color color;
  final Color? secondary;
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < sprite.lines; y++) {
      final row = sprite.rows[y];
      var x = 0;
      while (x < row.length) {
        final char = row[x];
        if (char == '0') {
          x++;
          continue;
        }
        final start = x;
        while (x < row.length && row[x] == char) {
          x++;
        }
        paint.color = char == '2' ? (secondary ?? color) : color;
        canvas.drawRect(
          Rect.fromLTWH(start * cell, y * cell, (x - start) * cell, cell),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelIconPainter old) =>
      old.sprite != sprite ||
      old.color != color ||
      old.secondary != secondary ||
      old.cell != cell;
}

class PixelDivider extends StatelessWidget {
  const PixelDivider({
    super.key,
    required this.color,
    this.height = kCell,
    this.gap = 1,
  });
  final Color color;
  final double height;
  final int gap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _PixelDividerPainter(color, gap),
    );
  }
}

class _PixelDividerPainter extends CustomPainter {
  _PixelDividerPainter(this.color, this.gap);
  final Color color;
  final int gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    final cells = (size.width / kCell).floor();
    for (var i = 0; i < cells; i += gap + 1) {
      canvas.drawRect(Rect.fromLTWH(i * kCell, 0, kCell, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PixelDividerPainter old) =>
      old.color != color || old.gap != gap;
}

// ---------------------------------------------------------------------------
// Interactive elements
// ---------------------------------------------------------------------------

class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.palette,
    this.icon,
    this.fill,
    this.foreground,
    this.border,
    this.height = 56,
    this.expand = false,
    this.enabled = true,
    this.danger = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final String label;
  final VoidCallback? onPressed;
  final PixelPalette palette;
  final PixelSprite? icon;
  final Color? fill;
  final Color? foreground;
  final Color? border;
  final double height;
  final bool expand;
  final bool enabled;
  final bool danger;
  final EdgeInsets padding;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final enabled = widget.enabled && widget.onPressed != null;
    final fg =
        widget.foreground ??
        (widget.fill != null
            ? p.accentInk
            : (widget.danger ? p.danger : p.text));
    final bg = widget.fill ?? (enabled ? p.panel : p.panelAlt);
    final bd =
        widget.border ??
        (widget.danger
            ? (enabled ? p.danger : p.outlineDim)
            : (enabled ? p.outline : p.outlineDim));
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          PixelIcon(widget.icon!, color: enabled ? fg : p.textFaint),
          const SizedBox(width: 12),
        ],
        PixelText(
          widget.label,
          color: enabled ? fg : p.textFaint,
          font: PixelFont.tiny,
          align: TextAlign.center,
        ),
      ],
    );
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: PixelPanel(
        palette: p,
        fill: bg,
        border: bd,
        shadow: p.shadow,
        shadowOffset: _pressed ? Offset.zero : const Offset(1, 1),
        radiusCells: 2,
        padding: EdgeInsets.zero,
        width: widget.expand ? double.infinity : null,
        child: AnimatedPadding(
          duration: Duration.zero,
          padding: EdgeInsets.only(
            left: widget.padding.left + (_pressed ? kCell : 0),
            right: widget.padding.right,
            top: (_pressed ? kCell : 0),
            bottom: widget.padding.bottom,
          ),
          child: SizedBox(
            height: widget.height,
            child: Center(child: content),
          ),
        ),
      ),
    );
    if (!widget.expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class PixelIconButton extends StatelessWidget {
  const PixelIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.palette,
    this.size = 44,
    this.iconColor,
    this.fill,
    this.border,
    this.tooltip,
    this.iconCell = kCell,
  });

  final PixelSprite icon;
  final VoidCallback? onPressed;
  final PixelPalette palette;
  final double size;
  final Color? iconColor;
  final Color? fill;
  final Color? border;
  final String? tooltip;
  final double iconCell;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: PixelShapePainter(
            fill: fill ?? Colors.transparent,
            border: border ?? palette.outline,
            radiusCells: 1,
            borderCells: 1,
            shadow: null,
          ),
          child: Center(
            child: PixelIcon(
              icon,
              color: onPressed == null
                  ? palette.textFaint
                  : (iconColor ?? palette.text),
              cell: iconCell,
            ),
          ),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class PixelSwitch extends StatefulWidget {
  const PixelSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.palette,
    this.enabled = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final PixelPalette palette;
  final bool enabled;

  @override
  State<PixelSwitch> createState() => _PixelSwitchState();
}

class _PixelSwitchState extends State<PixelSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: widget.value ? 1 : 0,
  );

  @override
  void didUpdateWidget(covariant PixelSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      widget.value ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.enabled && widget.onChanged != null
          ? () => widget.onChanged!(!widget.value)
          : null,
      child: CustomPaint(
        size: const Size(13 * kCell, 7 * kCell),
        painter: _PixelSwitchPainter(
          value: widget.value,
          enabled: widget.enabled,
          palette: p,
          animation: _controller,
        ),
      ),
    );
  }
}

class _PixelSwitchPainter extends CustomPainter {
  _PixelSwitchPainter({
    required this.value,
    required this.enabled,
    required this.palette,
    required this.animation,
  }) : super(repaint: animation);

  final bool value;
  final bool enabled;
  final PixelPalette palette;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    final cellsX = (size.width / kCell).floor();
    final cellsY = (size.height / kCell).floor();
    final track = PixelShapePainter(
      fill: value ? palette.accent : palette.panelAlt,
      border: palette.outline,
      borderCells: 1,
      radiusCells: 3,
      shadow: null,
    );
    track.paint(canvas, size);
    final travelCells = cellsX - 2 - 5;
    final t = animation.value.clamp(0.0, 1.0);
    // Quantise thumb travel to whole cells so it moves in sprite steps.
    final step = (t * travelCells).round();
    final thumbX = (1 + step) * kCell;
    paint.color = enabled
        ? (value ? palette.accentInk : palette.textDim)
        : palette.textFaint;
    canvas.drawRect(
      Rect.fromLTWH(thumbX, 1 * kCell, 5 * kCell, (cellsY - 2) * kCell),
      paint,
    );
    // one-cell highlight on the thumb
    paint.color = enabled ? palette.panelAlt : palette.panel;
    canvas.drawRect(
      Rect.fromLTWH(thumbX + kCell, 2 * kCell, 3 * kCell, kCell),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelSwitchPainter old) =>
      old.value != value || old.enabled != enabled || old.palette != palette;
}

class PixelSegmented<T> extends StatelessWidget {
  const PixelSegmented({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    required this.palette,
    this.icons,
    this.height = 52,
  });

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final PixelPalette palette;
  final List<PixelSprite>? icons;
  final double height;

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      palette: palette,
      fill: palette.panelAlt,
      border: palette.outline,
      shadow: palette.shadow,
      shadowOffset: const Offset(1, 1),
      radiusCells: 2,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: List.generate(values.length, (i) {
          final active = values[i] == selected;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(values[i]),
              child: PixelPanel(
                palette: palette,
                fill: active ? palette.accent : Colors.transparent,
                border: active ? palette.accent : Colors.transparent,
                borderCells: 1,
                radiusCells: 1,
                shadow: null,
                padding: EdgeInsets.zero,
                child: SizedBox(
                  height: height - 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icons != null) ...[
                        PixelIcon(
                          icons![i],
                          color: active ? palette.accentInk : palette.textDim,
                        ),
                        const SizedBox(width: 8),
                      ],
                      PixelText(
                        labels[i],
                        color: active ? palette.accentInk : palette.textDim,
                        font: PixelFont.tiny,
                        letterSpacing: 0,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class PixelDialogFrame extends StatelessWidget {
  const PixelDialogFrame({
    super.key,
    required this.title,
    required this.child,
    required this.palette,
    this.actions,
    this.onClose,
  });

  final String title;
  final Widget child;
  final PixelPalette palette;
  final Widget? actions;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 420,
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      child: PixelPanel(
        palette: palette,
        fill: palette.panel,
        border: palette.outline,
        shadow: palette.shadow,
        shadowOffset: const Offset(3, 3),
        radiusCells: 2,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: PixelText(
                    title,
                    color: palette.text,
                    font: PixelFont.large,
                    shadowColor: palette.outlineDim,
                  ),
                ),
                if (onClose != null)
                  PixelIconButton(
                    icon: PixelIcons.close,
                    onPressed: onClose,
                    palette: palette,
                    size: 44,
                    border: palette.outlineDim,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            PixelDivider(color: palette.outlineDim, gap: 1),
            const SizedBox(height: 16),
            Flexible(child: SingleChildScrollView(child: child)),
            if (actions != null) ...[const SizedBox(height: 16), actions!],
          ],
        ),
      ),
    );
  }
}

Future<T?> showPixelDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: dismissible,
    barrierLabel: 'dialog',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 1),
    pageBuilder: (context, animation, secondaryAnimation) {
      return SafeArea(
        child: Builder(
          builder: (context) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: builder(context),
              ),
            );
          },
        ),
      );
    },
  );
}

void showPixelToast(
  BuildContext context,
  String message, {
  required PixelPalette palette,
  bool error = false,
}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      return Positioned(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom + 104,
        child: IgnorePointer(
          child: Center(
            child: PixelPanel(
              palette: palette,
              fill: palette.panel,
              border: error ? palette.danger : palette.accent,
              shadow: palette.shadow,
              shadowOffset: const Offset(2, 2),
              radiusCells: 1,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PixelIcon(
                    error ? PixelIcons.close : PixelIcons.check,
                    color: error ? palette.danger : palette.accent,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: PixelText(
                      message,
                      color: palette.text,
                      font: PixelFont.tiny,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  overlay.insert(entry);
  Timer(const Duration(milliseconds: 1900), entry.remove);
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

class PixelLabel extends StatelessWidget {
  const PixelLabel(
    this.text, {
    super.key,
    required this.palette,
    this.color,
    this.font = PixelFont.tiny,
    this.align = TextAlign.left,
    this.shadow = false,
  });

  final String text;
  final PixelPalette palette;
  final Color? color;
  final PixelFont font;
  final TextAlign align;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return PixelText(
      text,
      color: color ?? palette.textDim,
      font: font,
      align: align,
      shadowColor: shadow ? palette.outlineDim : null,
    );
  }
}

class PixelSectionTitle extends StatelessWidget {
  const PixelSectionTitle({
    super.key,
    required this.title,
    required this.palette,
    this.trailing,
  });

  final String title;
  final PixelPalette palette;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: kCell * 2, height: kCell * 5, color: palette.accent),
        const SizedBox(width: 8),
        Expanded(
          child: PixelText(
            title,
            color: palette.text,
            font: PixelFont.large,
            shadowColor: palette.outlineDim,
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class PixelScaffold extends StatelessWidget {
  const PixelScaffold({
    super.key,
    required this.palette,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final PixelPalette palette;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return PixelBackground(
      palette: palette,
      child: Padding(padding: padding, child: child),
    );
  }
}
