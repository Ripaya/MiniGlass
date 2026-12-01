import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../state/app_store.dart';
import '../../state/timer_controller.dart';
import 'hourglass_model.dart';
import 'hourglass_painter.dart';

/// Hosts the hourglass model, its sprite painters and the two gestures:
/// a vertical swipe flips the glass and starts a fresh pour, a tap pauses or
/// resumes it. Timer progress is read directly by the painter so the rest of
/// the screen only rebuilds when the configured duration changes.
class HourglassView extends StatefulWidget {
  const HourglassView({
    super.key,
    required this.store,
    required this.model,
    required this.onEditTime,
    this.interactive = true,
  });

  final AppStore store;
  final HourglassModel model;
  final VoidCallback onEditTime;
  final bool interactive;

  static const int topMarginCells = 6;
  static const int bottomMarginCells = 8;

  static Size sizeFor(HourglassModel model) => Size(
        model.cols * kCell,
        (model.rows + topMarginCells + bottomMarginCells) * kCell,
      );

  @override
  State<HourglassView> createState() => _HourglassViewState();
}

class _HourglassViewState extends State<HourglassView>
    with TickerProviderStateMixin {
  late final AnimationController _flip;
  late final AnimationController _finishBurst;
  late final AnimationController _landBurst;
  late final AnimationController _nudge;
  final ValueNotifier<int> _ambient = ValueNotifier<int>(0);
  late final Listenable _repaint;

  TimerController get _timer => widget.store.timer;

  Timer? _ambientTimer;
  TimerStatus _lastStatus = TimerStatus.idle;
  bool _dragging = false;
  double _dragSign = 1;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _finishBurst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _landBurst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _nudge = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _lastStatus = _timer.status;
    _timer.addListener(_onTimerChanged);
    _repaint = Listenable.merge([
      _timer,
      _timer.progress,
      _timer.secondsLeft,
      _flip,
      _ambient,
      _finishBurst,
      _landBurst,
      _nudge,
    ]);
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant HourglassView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.timer.removeListener(_onTimerChanged);
      widget.store.timer.addListener(_onTimerChanged);
      _lastStatus = _timer.status;
      _syncAmbient();
    }
  }

  void _onTimerChanged() {
    final status = _timer.status;
    if (status == _lastStatus) return;
    _lastStatus = status;
    if (status == TimerStatus.finished) {
      _ambient.value++;
      _finishBurst.forward(from: 0);
      _landBurst.forward(from: 0);
    }
    if (status == TimerStatus.idle) {
      _dragging = false;
      _completing = false;
      _flip.value = 0;
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    final shouldTick = _timer.status == TimerStatus.running;
    if (shouldTick) {
      _ambientTimer ??= Timer.periodic(const Duration(milliseconds: 120), (_) {
        _ambient.value++;
      });
    } else {
      _ambientTimer?.cancel();
      _ambientTimer = null;
    }
  }

  @override
  void dispose() {
    _ambientTimer?.cancel();
    _timer.removeListener(_onTimerChanged);
    _flip.dispose();
    _finishBurst.dispose();
    _landBurst.dispose();
    _nudge.dispose();
    _ambient.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.interactive || _dragging || _completing) return;
    final timer = _timer;
    switch (timer.status) {
      case TimerStatus.running:
        timer.pause();
      case TimerStatus.paused:
        timer.resume();
      case TimerStatus.idle:
      case TimerStatus.finished:
        if (!timer.hasTime) {
          widget.onEditTime();
        } else {
          _nudge.forward(from: 0);
        }
    }
  }

  void _dragStart(DragStartDetails details) {
    if (!widget.interactive || _completing || _flip.isAnimating) return;
    _dragging = true;
    _flip.stop();
    _flip.value = 0;
    _dragSign = 1;
    _timer.holdForFlip();
  }

  void _dragUpdate(DragUpdateDetails details) {
    if (!_dragging || _completing) return;
    final dy = details.delta.dy;
    if (dy == 0) return;
    if (_flip.value == 0) _dragSign = dy > 0 ? 1 : -1;
    final travel = widget.model.rows * kCell * 0.56;
    if (travel <= 0) return;
    _flip.value =
        (_flip.value + (dy * _dragSign) / travel).clamp(0.0, 1.0);
  }

  void _dragEnd(DragEndDetails details) {
    if (!_dragging || _completing) return;
    _dragging = false;
    if (_flip.value >= 0.42) {
      _completeFlip();
    } else {
      _cancelFlip();
    }
  }

  void _dragCancel() {
    if (!_dragging) return;
    _dragging = false;
    _cancelFlip();
  }

  Future<void> _cancelFlip() async {
    _timer.cancelFlipHold();
    await _flip.animateBack(
      0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  Future<void> _completeFlip() async {
    _completing = true;
    final remaining = 1 - _flip.value;
    await _flip.animateTo(
      1,
      duration: Duration(milliseconds: (180 + remaining * 300).round()),
      curve: Curves.easeOut,
    );
    if (!mounted) return;
    _flip.value = 0;
    _completing = false;
    if (!_timer.hasTime) {
      _timer.cancelFlipHold();
      widget.onEditTime();
      return;
    }
    _timer.startFreshAfterFlip();
    _landBurst.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final size = HourglassView.sizeFor(model);
    return Semantics(
      label: 'Hourglass timer',
      hint: 'Swipe vertically to flip and start. Tap to pause or resume.',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        onVerticalDragStart: _dragStart,
        onVerticalDragUpdate: _dragUpdate,
        onVerticalDragEnd: _dragEnd,
        onVerticalDragCancel: _dragCancel,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: CustomPaint(
            painter: HourglassPainter(
              model: model,
              palette: context.palette,
              timer: _timer,
              flip: _flip,
              pulse: const AlwaysStoppedAnimation<double>(0),
              finishBurst: _finishBurst,
              landBurst: _landBurst,
              nudge: _nudge,
              ambient: _ambient,
              topMarginCells: HourglassView.topMarginCells,
              bottomMarginCells: HourglassView.bottomMarginCells,
              direction: 1,
              repaint: _repaint,
            ),
          ),
        ),
      ),
    );
  }
}
