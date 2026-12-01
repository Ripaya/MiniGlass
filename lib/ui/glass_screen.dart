import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../state/app_store.dart';
import '../state/models.dart';
import '../state/timer_controller.dart';
import 'hourglass/hourglass_model.dart';
import 'hourglass/hourglass_view.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';
import 'time_editor.dart';

class GlassScreen extends StatelessWidget {
  const GlassScreen({super.key, required this.store});

  final AppStore store;

  Future<void> _editTime(BuildContext context) async {
    final result = await showTimeEditor(
      context,
      initialSeconds: store.timer.totalSeconds,
    );
    if (result != null) {
      store.setTimerDuration(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: HourglassStage(
                  store: store,
                  onEditTime: () => _editTime(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: TimeBox(
                    store: store,
                    palette: p,
                    onTap: () => _editTime(context),
                  ),
                ),
              ),
              SizedBox(height: bottomInset + 108),
            ],
          ),
        );
      },
    );
  }
}

class HourglassStage extends StatefulWidget {
  const HourglassStage({
    super.key,
    required this.store,
    required this.onEditTime,
  });

  final AppStore store;
  final VoidCallback onEditTime;

  @override
  State<HourglassStage> createState() => _HourglassStageState();
}

class _HourglassStageState extends State<HourglassStage> {
  HourglassModel? _model;
  int _cols = 0;
  int _rows = 0;
  int _seconds = -1;

  HourglassModel _modelFor(int cols, int rows, int seconds) {
    final cached = _model;
    if (cached != null &&
        _cols == cols &&
        _rows == rows &&
        _seconds == seconds) {
      return cached;
    }
    _cols = cols;
    _rows = rows;
    _seconds = seconds;
    _model = HourglassModel.build(
      cols: cols,
      rows: rows,
      totalSeconds: seconds,
    );
    return _model!;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth - 24;
        final maxHeight = constraints.maxHeight - 12;
        final marginCells =
            HourglassView.topMarginCells + HourglassView.bottomMarginCells;
        final widthCells = max(1, (maxWidth / kCell).floor());
        final heightCells = max(1, (maxHeight / kCell).floor()) - marginCells;
        var cols = min(89, min(widthCells, (heightCells / 1.32).floor()));
        cols = max(21, cols);
        if (cols.isEven) cols -= 1;
        var rows = min(heightCells, (cols * 1.32).round());
        rows = max(34, rows);
        final model = _modelFor(cols, rows, widget.store.timer.totalSeconds);
        return Center(
          child: HourglassView(
            store: widget.store,
            model: model,
            onEditTime: widget.onEditTime,
          ),
        );
      },
    );
  }
}

class TimeBox extends StatefulWidget {
  const TimeBox({
    super.key,
    required this.store,
    required this.palette,
    required this.onTap,
  });

  final AppStore store;
  final PixelPalette palette;
  final VoidCallback onTap;

  @override
  State<TimeBox> createState() => _TimeBoxState();
}

class _TimeBoxState extends State<TimeBox> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final timer = widget.store.timer;
    final p = widget.palette;
    return AnimatedBuilder(
      animation: timer,
      builder: (context, _) {
        return ValueListenableBuilder<int>(
          valueListenable: timer.secondsLeft,
          builder: (context, secondsLeft, _) {
            final display = switch (timer.status) {
              TimerStatus.running => secondsLeft,
              TimerStatus.paused => secondsLeft,
              TimerStatus.idle => timer.totalSeconds,
              TimerStatus.finished => 0,
            };
            final color = timer.status == TimerStatus.paused
                ? p.textDim
                : (timer.status == TimerStatus.finished ? p.accent : p.text);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) {
                setState(() => _pressed = false);
                widget.onTap();
              },
              onTapCancel: () => setState(() => _pressed = false),
              child: PixelPanel(
                palette: p,
                fill: _pressed ? p.panelAlt : p.panel,
                border: p.outline,
                shadow: p.shadow,
                shadowOffset: _pressed ? const Offset(1, 1) : const Offset(2, 2),
                radiusCells: 2,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: SizedBox(
                  width: 52 * kCell,
                  child: Center(
                    child: PixelText(
                      formatHms(display),
                      color: color,
                      font: PixelFont.large,
                      shadowColor:
                          timer.status == TimerStatus.idle ? p.outlineDim : null,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
