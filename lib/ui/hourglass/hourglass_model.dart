import 'dart:math';

/// Material ids used by the static hourglass grid.
const int matEmpty = 0;
const int matFrameHi = 1;
const int matFrame = 2;
const int matFrameLo = 3;
const int matGlass = 4;
const int matGlassHi = 5;
const int matDark = 6;
const int matGlassLo = 7;

class HgRun {
  const HgRun(this.x0, this.x1, this.y, this.mat);
  final int x0;
  final int x1;
  final int y;
  final int mat;
}

class HgCell {
  const HgCell(this.x, this.y);
  final int x;
  final int y;
}

class HourglassModel {
  HourglassModel._({
    required this.cols,
    required this.rows,
    required this.totalSeconds,
    required this.grains,
    required this.cx,
    required this.capH,
    required this.topY,
    required this.neckY,
    required this.bottomEndY,
    required this.staticRuns,
    required this.topOrder,
    required this.bottomOrder,
    required this.bottomSurface,
    required this.topCapacity,
    required this.bottomCapacity,
  });

  final int cols;
  final int rows;
  final int totalSeconds;
  final int grains;
  final int cx;
  final int capH;
  final int topY;
  final int neckY;
  final int bottomEndY;
  final List<HgRun> staticRuns;

  /// Cells are stored in removal order: after k cells have fallen, the
  /// remaining sand is topOrder[k..].
  final List<HgCell> topOrder;

  /// Cells are stored in fill order: after k cells have fallen, the pile is
  /// bottomOrder[0..k].
  final List<HgCell> bottomOrder;

  /// bottomSurface[k] is the highest occupied row of the pile after k grains.
  final List<int> bottomSurface;

  final int topCapacity;
  final int bottomCapacity;

  static HourglassModel build({
    required int cols,
    required int rows,
    required int totalSeconds,
  }) {
    cols = max(21, cols | 1); // Keep the silhouette symmetrical and odd.
    rows = max(34, rows);
    final cx = (cols - 1) ~/ 2;
    final capH = rows > 58 ? 4 : 3;
    final topY = capH + 1;
    final neckY = (rows / 2).floor();
    final bottomEndY = rows - capH - 2;
    final maxHalf = max(4, cx - 5);

    final grid = List<int>.filled(cols * rows, matEmpty);
    void setCell(int x, int y, int mat) {
      if (x < 0 || x >= cols || y < 0 || y >= rows) return;
      grid[y * cols + x] = mat;
    }

    int halfAt(double t) {
      final eased = pow(cos(t * pi / 2), 0.62).toDouble();
      return max(1, (1.2 + (maxHalf - 1.2) * eased).round());
    }

    // Caps.
    for (var y = 0; y < capH; y++) {
      for (var x = 1; x < cols - 1; x++) {
        if (y == 0) {
          setCell(x, y, matFrameHi);
        } else if (y == capH - 1) {
          setCell(x, y, matFrameLo);
        } else {
          setCell(x, y, matFrame);
        }
      }
    }
    for (var y = rows - capH; y < rows; y++) {
      final fromTop = y - (rows - capH);
      for (var x = 1; x < cols - 1; x++) {
        if (fromTop == capH - 1) {
          setCell(x, y, matFrameHi);
        } else if (fromTop == 0) {
          setCell(x, y, matFrameLo);
        } else {
          setCell(x, y, matFrame);
        }
      }
      if (fromTop > 0 && fromTop < capH - 1) {
        setCell(0, y, matFrame);
        setCell(cols - 1, y, matFrame);
      }
    }
    // Cap end steps and rivets.
    for (var y = 1; y < capH - 1; y++) {
      setCell(0, y, matFrame);
      setCell(cols - 1, y, matFrame);
    }
    for (final rx in [4, cols - 5]) {
      setCell(rx, 2, matFrameHi);
      if (capH > 3) setCell(rx, 3, matFrameLo);
    }
    for (final rx in [4, cols - 5]) {
      setCell(rx, rows - 3, matFrameLo);
      setCell(rx, rows - 2, matFrameHi);
    }

    // Posts.
    final leftPost = [2, 3];
    final rightPost = [cols - 4, cols - 3];
    for (var y = capH; y < rows - capH; y++) {
      final band = ((y - capH) ~/ 6) % 2;
      final darkBand = (y - capH) % 6 == 0;
      for (final x in leftPost) {
        var mat = x == 2 ? matFrame : matFrameLo;
        if (darkBand) mat = matFrameLo;
        if (band == 1 && x == 2) mat = matFrameHi;
        setCell(x, y, mat);
      }
      for (final x in rightPost) {
        var mat = x == rightPost.first ? matFrameLo : matFrame;
        if (darkBand) mat = matFrameLo;
        setCell(x, y, mat);
      }
    }
    for (final x in [2, 3, cols - 4, cols - 3]) {
      setCell(x, capH + 2, matFrameHi);
      setCell(x, rows - capH - 3, matFrameLo);
    }

    // Glass outline + reflections.
    int drawBulbGlass({
      required int fromY,
      required int toY,
      required bool top,
    }) {
      var previousHalf = -1;
      for (var y = fromY; y <= toY; y++) {
        final denom = max(1, (top ? (neckY - 2 - topY) : (bottomEndY - (neckY + 2))));
        final t = top
            ? (y - topY) / denom
            : (bottomEndY - y) / denom;
        final half = halfAt(t.clamp(0.0, 1.0).toDouble());
        final left = cx - half;
        final right = cx + half;
        if (previousHalf >= 0) {
          final prevLeft = cx - previousHalf;
          final prevRight = cx + previousHalf;
          if (left < prevLeft) {
            for (var x = left; x < prevLeft; x++) {
              setCell(x, y, matGlassHi);
            }
          } else if (left > prevLeft) {
            for (var x = prevLeft; x <= left; x++) {
              setCell(x, y, matGlassLo);
            }
          }
          if (right > prevRight) {
            for (var x = prevRight + 1; x <= right; x++) {
              setCell(x, y, matGlass);
            }
          } else if (right < prevRight) {
            for (var x = right; x <= prevRight; x++) {
              setCell(x, y, matGlassLo);
            }
          }
        }
        setCell(left, y, y % 3 == 0 ? matGlassHi : matGlass);
        setCell(right, y, matGlass);
        previousHalf = half;
      }
      return previousHalf;
    }

    drawBulbGlass(fromY: topY, toY: neckY - 2, top: true);
    drawBulbGlass(fromY: neckY + 2, toY: bottomEndY, top: false);

    // Top/bottom glass rims.
    for (var x = cx - maxHalf + 2; x <= cx + maxHalf - 2; x++) {
      setCell(x, topY, x % 4 == 0 ? matGlassHi : matGlass);
      setCell(x, bottomEndY, x % 4 == 0 ? matGlassHi : matGlass);
    }

    // A couple of stair-stepped glints inside each bulb.
    for (var i = 0; i < 5; i++) {
      final halfTop = halfAt((i * 2.0 / max(1, neckY - 2 - topY)).clamp(0.0, 1.0));
      final halfBottom =
          halfAt((i * 2.0 / max(1, bottomEndY - (neckY + 2))).clamp(0.0, 1.0));
      setCell(cx - halfTop + 2 + i, topY + 3 + i * 2, matGlassHi);
      setCell(cx - halfBottom + 2 + i, bottomEndY - 3 - i * 2, matGlassHi);
    }

    // Neck collar.
    for (var y = neckY - 1; y <= neckY + 1; y++) {
      for (var x = cx - 4; x <= cx - 3; x++) {
        setCell(x, y, y == neckY ? matFrame : matFrameLo);
      }
      for (var x = cx + 3; x <= cx + 4; x++) {
        setCell(x, y, y == neckY ? matFrame : matFrameLo);
      }
    }
    for (var y = neckY - 1; y <= neckY + 1; y++) {
      setCell(cx - 2, y, matGlassHi);
      setCell(cx + 2, y, matGlass);
    }

    // Interior sand cells.
    List<HgCell> bulbInterior({required int fromY, required int toY, required bool top}) {
      final cells = <HgCell>[];
      for (var y = fromY; y <= toY; y++) {
        final denom = max(1, (top ? (neckY - 2 - topY) : (bottomEndY - (neckY + 2))));
        final t = top ? (y - topY) / denom : (bottomEndY - y) / denom;
        final half = halfAt(t.clamp(0.0, 1.0).toDouble());
        for (var x = cx - half + 1; x <= cx + half - 1; x++) {
          if (x <= 4 || x >= cols - 5) continue;
          cells.add(HgCell(x, y));
        }
      }
      return cells;
    }

    final topInterior = bulbInterior(
      fromY: topY + 1,
      toY: neckY - 2,
      top: true,
    );
    final bottomInterior = bulbInterior(
      fromY: neckY + 2,
      toY: bottomEndY - 1,
      top: false,
    );

    final topCapacity = topInterior.length;
    final bottomCapacity = bottomInterior.length;
    final capacity = min(topCapacity, bottomCapacity);
    final desired = _grainCount(totalSeconds, capacity);

    int distance(int x) => (x - cx).abs();

    // Fill from the neck upward, centre first. Taking the first N gives the
    // starting top bulb its volume, with more sand for longer timers.
    final sortedForTop = List<HgCell>.of(topInterior)
      ..sort((a, b) {
        final yCompare = b.y.compareTo(a.y);
        if (yCompare != 0) return yCompare;
        final d = distance(a.x).compareTo(distance(b.x));
        if (d != 0) return d;
        return a.x.compareTo(b.x);
      });
    final selectedTop = sortedForTop.take(desired).toList();
    selectedTop.sort((a, b) {
      final yCompare = a.y.compareTo(b.y);
      if (yCompare != 0) return yCompare;
      final d = distance(a.x).compareTo(distance(b.x));
      if (d != 0) return d;
      return a.x.compareTo(b.x);
    });

    int hash(int x, int y) => (x * 73 + y * 151 + x * y * 19) & 0x7fffffff;
    final sortedForBottom = List<HgCell>.of(bottomInterior)
      ..sort((a, b) {
        final sa = (bottomEndY - a.y) * 1.7 + distance(a.x) * 1.0 + (hash(a.x, a.y) % 7) * 0.03;
        final sb = (bottomEndY - b.y) * 1.7 + distance(b.x) * 1.0 + (hash(b.x, b.y) % 7) * 0.03;
        return sa.compareTo(sb);
      });
    final bottomOrder = sortedForBottom.take(desired).toList();
    final bottomSurface = List<int>.filled(desired + 1, bottomEndY - 1);
    var surface = bottomEndY - 1;
    for (var i = 0; i < bottomOrder.length; i++) {
      surface = min(surface, bottomOrder[i].y);
      bottomSurface[i + 1] = surface;
    }

    // Merge the static grid into horizontal runs.
    final runs = <HgRun>[];
    for (var y = 0; y < rows; y++) {
      var x = 0;
      while (x < cols) {
        final mat = grid[y * cols + x];
        if (mat == matEmpty) {
          x++;
          continue;
        }
        final start = x;
        x++;
        while (x < cols && grid[y * cols + x] == mat) {
          x++;
        }
        runs.add(HgRun(start, x - 1, y, mat));
      }
    }

    return HourglassModel._(
      cols: cols,
      rows: rows,
      totalSeconds: totalSeconds,
      grains: desired,
      cx: cx,
      capH: capH,
      topY: topY,
      neckY: neckY,
      bottomEndY: bottomEndY,
      staticRuns: runs,
      topOrder: selectedTop,
      bottomOrder: bottomOrder,
      bottomSurface: bottomSurface,
      topCapacity: topCapacity,
      bottomCapacity: bottomCapacity,
    );
  }

  static int _grainCount(int seconds, int capacity) {
    if (seconds <= 0 || capacity <= 0) return 0;
    final minutes = seconds / 60.0;
    final norm = log(1 + minutes) / log(181.0);
    final fraction = (0.30 + 0.64 * pow(norm, 0.9).toDouble()).clamp(0.30, 0.95);
    return max(1, min(capacity, (capacity * fraction).round()));
  }
}
