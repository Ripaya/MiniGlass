import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../state/timer_controller.dart';
import 'hourglass_model.dart';

class HourglassPainter extends CustomPainter {
  HourglassPainter({
    required this.model,
    required this.palette,
    required this.timer,
    required this.flip,
    required this.pulse,
    required this.finishBurst,
    required this.landBurst,
    required this.nudge,
    required this.ambient,
    required this.topMarginCells,
    required this.bottomMarginCells,
    required this.direction,
    super.repaint,
  });

  final HourglassModel model;
  final PixelPalette palette;
  final TimerController timer;
  final Animation<double> flip;
  final Animation<double> pulse;
  final Animation<double> finishBurst;
  final Animation<double> landBurst;
  final Animation<double> nudge;
  final ValueListenable<int> ambient;
  final int topMarginCells;
  final int bottomMarginCells;
  final int direction;

  static const double cell = kCell;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = false;
    // Twelve sprite steps per half-turn: the glass flips like a hand-drawn
    // 16-bit animation instead of a smoothly interpolated 3D object.
    final flipStep = (flip.value * 12).round() / 12;
    final angle = flipStep * pi;
    final rawCos = cos(angle);
    final cosA = rawCos.abs() < 0.045 ? 0.045 * (rawCos < 0 ? -1 : 1) : rawCos;
    final lift = (sin(angle) * 2.4).round();
    final pulseShift =
        (sin(pulse.value * pi * 3) *
                (timer.status == TimerStatus.paused ? 1.0 : 0.7))
            .round();
    final nudgeShift = (sin(nudge.value * pi * 5) * (1 - nudge.value) * 2)
        .round();
    final xShift = pulseShift + nudgeShift;
    final progress = timer.progress.value;
    final removed = (progress * model.grains).round().clamp(0, model.grains);
    final visualRemoved = flipStep >= 0.5 ? 0 : removed;
    final visualProgress = flipStep >= 0.5
        ? 0.0
        : (model.grains == 0 ? 0.0 : visualRemoved / model.grains);

    _drawShadow(canvas, paint, size, cosA, xShift, lift);
    final originY = topMarginCells - lift;
    for (final run in model.staticRuns) {
      _drawSpan(
        canvas,
        paint,
        run.x0,
        run.x1,
        originY + run.y,
        _matColor(run.mat),
        cosA,
        xShift,
      );
    }

    // A finished pour keeps every grain at the bottom.
    final topRemaining = model.grains - visualRemoved;
    final activeTopStart = visualRemoved;
    for (var i = activeTopStart; i < model.grains; i++) {
      final c = model.topOrder[i];
      _drawCell(
        canvas,
        paint,
        c.x,
        originY + c.y,
        _sandColor(c.x, c.y, false),
        cosA,
        xShift,
      );
    }
    for (var i = 0; i < visualRemoved; i++) {
      final c = model.bottomOrder[i];
      _drawCell(
        canvas,
        paint,
        c.x,
        originY + c.y,
        _sandColor(c.x, c.y, true),
        cosA,
        xShift,
      );
    }

    if (topRemaining > 0) {
      final surface = model.topOrder[activeTopStart];
      _drawCell(
        canvas,
        paint,
        surface.x,
        originY + surface.y,
        palette.highlight,
        cosA,
        xShift,
      );
    }
    if (visualRemoved > 0) {
      final top = model.bottomSurface[visualRemoved];
      final cx = model.cx;
      for (var dx = -1; dx <= 1; dx++) {
        _drawCell(
          canvas,
          paint,
          (cx + dx).clamp(0, model.cols - 1),
          originY + top,
          dx == 0 ? palette.highlight : palette.sandAlt,
          cosA,
          xShift,
        );
      }
    }

    if (model.grains > 0 &&
        (timer.status == TimerStatus.running ||
            timer.status == TimerStatus.paused)) {
      _drawStream(
        canvas,
        paint,
        originY,
        cosA,
        xShift,
        visualRemoved,
        visualProgress,
      );
    }

    _drawAmbientSparkles(canvas, paint, originY, cosA, xShift);
    _drawFlipDust(canvas, paint, originY, cosA, xShift);
    _drawBurst(canvas, paint, finishBurst.value, originY, xShift, 1.0);
    _drawBurst(canvas, paint, landBurst.value, originY, xShift, 0.55);

    if (finishBurst.value > 0 && finishBurst.value < 0.75) {
      final flashOn = (ambient.value % 2) == 0;
      if (flashOn) {
        for (var x = 1; x < model.cols - 1; x += 3) {
          _drawCell(
            canvas,
            paint,
            x,
            originY + model.rows - 1,
            palette.highlight,
            cosA,
            xShift,
          );
        }
      }
    }
  }

  Color _matColor(int mat) {
    switch (mat) {
      case matFrameHi:
        return palette.frameHighlight;
      case matFrame:
        return palette.frame;
      case matFrameLo:
        return palette.frameShadow;
      case matGlassHi:
        return palette.glassShine;
      case matGlass:
        return palette.glass;
      case matGlassLo:
        return palette.outlineDim;
      case matDark:
        return palette.outline;
      default:
        return palette.outlineDim;
    }
  }

  Color _sandColor(int x, int y, bool bottom) {
    final h = (x * 31 + y * 17 + (bottom ? 5 : 0)) % 41;
    if (h == 0) return palette.highlight;
    if (h < 5) return palette.sandAlt;
    return palette.sand;
  }

  void _drawShadow(
    Canvas canvas,
    Paint paint,
    Size size,
    double cosA,
    int xShift,
    int lift,
  ) {
    final centerCell = model.cx + 0.5;
    final baseY = topMarginCells + model.rows + 1;
    final w = (model.cols * 0.62 * (0.55 + 0.45 * cosA.abs())).round();
    if (w < 3) return;
    final shadowColor = palette.isDark ? palette.outlineDim : palette.shadow;
    paint.color = shadowColor;
    final widths = [(w * 0.58).round(), (w * 0.88).round(), (w * 0.58).round()];
    for (var row = 0; row < widths.length; row++) {
      final rowWidth = widths[row];
      final y = baseY + row;
      final start = (centerCell + xShift - rowWidth / 2).round();
      for (var i = 0; i < rowWidth; i++) {
        if ((i + row) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH((start + i) * cell, y * cell, cell, cell),
            paint,
          );
        }
      }
    }
  }

  void _drawSpan(
    Canvas canvas,
    Paint paint,
    int x0,
    int x1,
    int y,
    Color color,
    double cosA,
    int xShift,
  ) {
    final center = model.cx + 0.5;
    final t0 = center + (x0 - center) * cosA;
    final t1 = center + (x1 + 1 - center) * cosA;
    final a = t0 < t1 ? t0 : t1;
    final b = t0 < t1 ? t1 : t0;
    final start = a.round();
    final end = max(start + 1, b.round());
    paint.color = color;
    canvas.drawRect(
      Rect.fromLTWH(
        (start + xShift) * cell,
        y * cell,
        (end - start) * cell,
        cell,
      ),
      paint,
    );
  }

  void _drawCell(
    Canvas canvas,
    Paint paint,
    int x,
    int y,
    Color color,
    double cosA,
    int xShift,
  ) {
    _drawSpan(canvas, paint, x, x, y, color, cosA, xShift);
  }

  void _drawStream(
    Canvas canvas,
    Paint paint,
    int originY,
    double cosA,
    int xShift,
    int removed,
    double visualProgress,
  ) {
    final paused = timer.status == TimerStatus.paused;
    final phase = paused ? 3 : ambient.value % 8;
    final startY = model.neckY + 2;
    final endY = max(startY, model.bottomSurface[removed] - 1);
    for (var y = startY; y <= endY; y++) {
      final rel = y - startY;
      if (!paused && (rel + phase) % 3 == 1) continue;
      final jitter = ((y * 7 + phase * 3) % 3) - 1;
      final x = (model.cx + jitter).clamp(1, model.cols - 2).toInt();
      _drawCell(
        canvas,
        paint,
        x,
        originY + y,
        (rel + phase) % 4 == 0
            ? palette.highlight
            : (paused ? palette.sandAlt : palette.sand),
        cosA,
        xShift,
      );
      if ((y + phase) % 5 == 0) {
        _drawCell(
          canvas,
          paint,
          (x + (phase.isEven ? 1 : -1)).clamp(1, model.cols - 2).toInt(),
          originY + y,
          palette.sandAlt,
          cosA,
          xShift,
        );
      }
    }
    if (!paused && endY >= startY) {
      for (var i = 0; i < 3; i++) {
        final dx = (phase + i) % 3 - 1;
        _drawCell(
          canvas,
          paint,
          (model.cx + dx).clamp(1, model.cols - 2).toInt(),
          originY + endY,
          i == 0 ? palette.highlight : palette.sandAlt,
          cosA,
          xShift,
        );
      }
    }
    if (paused) {
      _drawCell(
        canvas,
        paint,
        model.cx,
        originY + startY - 1,
        palette.highlight,
        cosA,
        xShift,
      );
    }
    // visualProgress keeps the analyzer honest about the value being used for
    // future stream shaping while it remains purely time-derived.
    if (visualProgress < 0) return;
  }

  void _drawAmbientSparkles(
    Canvas canvas,
    Paint paint,
    int originY,
    double cosA,
    int xShift,
  ) {
    final tick = ambient.value;
    final every = timer.status == TimerStatus.running ? 9 : 17;
    if (tick % every != 0) return;
    final rng = Random(tick ~/ every);
    final count = timer.status == TimerStatus.running ? 2 : 1;
    for (var i = 0; i < count; i++) {
      final x = 5 + rng.nextInt(max(1, model.cols - 10));
      final y = 2 + rng.nextInt(max(1, model.rows - 6));
      _drawCell(canvas, paint, x, originY + y, palette.highlight, cosA, xShift);
    }
  }

  void _drawFlipDust(
    Canvas canvas,
    Paint paint,
    int originY,
    double cosA,
    int xShift,
  ) {
    final t = (flip.value * 12).round() / 12;
    if (t <= 0.08 || t >= 0.92) return;
    final tick = ambient.value;
    final edge = (model.cols / 2 * cosA.abs()).round() + 2;
    for (var i = 0; i < 3; i++) {
      final side = i.isEven ? -1 : 1;
      final x = model.cx + side * (edge + (tick + i) % 2);
      final y = originY + model.rows - 4 - ((tick + i * 3) % 5);
      if (x < 0 || x >= model.cols) continue;
      _drawCell(
        canvas,
        paint,
        x,
        y,
        i.isEven ? palette.sandAlt : palette.highlight,
        cosA,
        xShift,
      );
    }
  }

  void _drawBurst(
    Canvas canvas,
    Paint paint,
    double t,
    int originY,
    int xShift,
    double scale,
  ) {
    if (t <= 0 || t >= 1) return;
    final baseY = originY + model.rows + 1;
    final center = model.cx + 0.5 + xShift;
    final count = 14;
    for (var i = 0; i < count; i++) {
      if (t > 0.55 && i.isOdd) continue;
      final a = i / count * pi * 2 + 0.35;
      final dx = (cos(a) * t * 8 * scale).round();
      final dy = (sin(a) * t * 4 * scale - t * 3 * scale).round();
      final x = (center + dx).round();
      final y = baseY + dy;
      final color = i % 3 == 0
          ? palette.highlight
          : (i.isEven ? palette.sand : palette.sandAlt);
      _drawCell(canvas, paint, x, y, color, 1, 0);
    }
  }

  @override
  bool shouldRepaint(covariant HourglassPainter oldDelegate) {
    return oldDelegate.model != model ||
        oldDelegate.palette != palette ||
        oldDelegate.timer != timer ||
        oldDelegate.flip != flip ||
        oldDelegate.topMarginCells != topMarginCells ||
        oldDelegate.bottomMarginCells != bottomMarginCells;
  }
}
