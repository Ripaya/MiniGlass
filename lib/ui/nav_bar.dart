import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';

/// Fixed-width floating capsule. Switching tabs morphs the slot widths while
/// the total width never changes, so the bar cannot drift or resize.
class PixelNavBar extends StatefulWidget {
  const PixelNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.palette,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final PixelPalette palette;

  static const int activeCells = 40;
  static const int inactiveCells = 14;
  static const int totalCells = activeCells + inactiveCells + inactiveCells;

  @override
  State<PixelNavBar> createState() => _PixelNavBarState();
}

class _PixelNavBarState extends State<PixelNavBar>
    with SingleTickerProviderStateMixin {
  static const List<String> _labels = ['GLASS', 'STATS', 'SETTINGS'];
  static const List<PixelSprite> _icons = [
    PixelIcons.hourglass,
    PixelIcons.stats,
    PixelIcons.settings,
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late int _from = widget.index;
  late int _to = widget.index;

  @override
  void didUpdateWidget(covariant PixelNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != _to) {
      _from = _to;
      _to = widget.index;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _widthCells(int tab, double t) {
    final fromActive = _from == tab;
    final toActive = _to == tab;
    final from =
        (fromActive ? PixelNavBar.activeCells : PixelNavBar.inactiveCells)
            .toDouble();
    final to = (toActive ? PixelNavBar.activeCells : PixelNavBar.inactiveCells)
        .toDouble();
    if (_from == _to) return to;
    // Snap the capsule to whole art cells. A 16-bit bar grows in sprite
    // steps, never in sub-pixel increments.
    return (from + (to - from) * t).roundToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Semantics(
      container: true,
      label: 'Navigation',
      child: SizedBox(
        width: PixelNavBar.totalCells * kCell,
        height: 16 * kCell + 8,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final raw = _from == _to
                ? 1.0
                : Curves.easeInOutCubic.transform(_controller.value);
            final t = _from == _to ? 0.0 : raw;
            final widths = [for (var j = 0; j < 3; j++) _widthCells(j, t)];
            // Independent rounding can lose or gain a cell mid-morph. Give
            // the difference to the trailing slot so the capsule stays 68.
            final drift =
                PixelNavBar.totalCells - widths.reduce((a, b) => a + b);
            if (drift != 0) widths[2] += drift;
            var left = 0.0;
            final lefts = <double>[];
            for (final width in widths) {
              lefts.add(left);
              left += width;
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: PixelNavBar.totalCells * kCell,
                  height: 16 * kCell,
                  child: CustomPaint(
                    painter: PixelShapePainter(
                      fill: p.panel,
                      border: p.outline,
                      shadow: p.shadow,
                      shadowOffset: const Offset(1, 2),
                      radiusCells: 8,
                      borderCells: 1,
                    ),
                  ),
                ),
                for (var j = 0; j < 3; j++)
                  Positioned(
                    left: (lefts[j] + 2) * kCell,
                    top: 2 * kCell,
                    width: (widths[j] - 4).clamp(0, 40) * kCell,
                    height: 12 * kCell,
                    child: Opacity(
                      opacity: _steppedOpacity(
                        j == _from
                            ? (_from == _to ? 1 : 1 - t)
                            : (j == _to && _from != _to ? t : 0),
                      ),
                      child: CustomPaint(
                        painter: PixelShapePainter(
                          fill: p.accent,
                          border: null,
                          borderCells: 0,
                          radiusCells: 6,
                          shadow: null,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  top: 0,
                  width: PixelNavBar.totalCells * kCell,
                  height: 16 * kCell,
                  child: Row(
                    children: [
                      for (var j = 0; j < 3; j++) _slot(j, widths[j], p),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _slot(int index, double widthCells, PixelPalette p) {
    final labelOpacity = _steppedOpacity(
      index == _from
          ? (_from == _to ? 1.0 : 1 - _controller.value)
          : (index == _to && _from != _to ? _controller.value : 0.0),
    );
    final iconOpacity = 1 - labelOpacity;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (index != widget.index) widget.onChanged(index);
      },
      child: SizedBox(
        width: widthCells * kCell,
        height: 16 * kCell,
        child: ClipRect(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: iconOpacity,
                child: PixelIcon(_icons[index], color: p.textDim, cell: kCell),
              ),
              Opacity(
                opacity: labelOpacity,
                child: PixelText(
                  _labels[index],
                  color: p.accentInk,
                  font: PixelFont.tiny,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

double _steppedOpacity(double value) => (value * 4).round() / 4;
