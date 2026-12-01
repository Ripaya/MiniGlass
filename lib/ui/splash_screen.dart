import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/theme.dart';
import '../state/models.dart';
import '../state/timer_controller.dart';
import 'hourglass/hourglass_model.dart';
import 'hourglass/hourglass_painter.dart';

/// A pure black launch animation: the white pixel hourglass flips once and
/// dissolves into the app. The palette is intentionally fixed to monochrome
/// black/white, matching the launcher icon.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final TimerController _timer;
  late final AnimationController _flip;
  late final AnimationController _fade;
  late final Animation<double> _steppedFade;
  final ValueNotifier<int> _ambient = ValueNotifier<int>(0);
  Timer? _startTimer;
  Timer? _fadeTimer;
  Timer? _watchdog;
  bool _finished = false;

  static const int _cols = 41;
  static const int _rows = 55;
  static const int _topMargin = 4;
  static const int _bottomMargin = 6;
  static final HourglassModel _model = HourglassModel.build(
    cols: _cols,
    rows: _rows,
    totalSeconds: 1800,
  );
  static final PixelPalette _palette = PixelPalette.resolve(
    const AppSettings(themeMode: AppThemeMode.dark, oledDark: true),
    Brightness.dark,
  );

  @override
  void initState() {
    super.initState();
    _timer = TimerController(initialSeconds: 1800);
    _timer.progress.value = 0.55;
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 980),
    );
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );
    _steppedFade = _SteppedAnimation(_fade, 5);
    _flip.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _fadeTimer = Timer(const Duration(milliseconds: 160), () {
          if (!mounted) return;
          _fade.animateTo(
            0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeIn,
          );
        });
      }
    });
    _fade.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) _finish();
    });
    _startTimer = Timer(const Duration(milliseconds: 220), () {
      if (mounted) _flip.forward();
    });
    // The splash is decorative. If the ticker is ever throttled or a frame is
    // dropped, this guarantees the app still becomes reachable.
    _watchdog = Timer(const Duration(seconds: 3), _finish);
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _watchdog?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _fadeTimer?.cancel();
    _watchdog?.cancel();
    _flip.dispose();
    _fade.dispose();
    _ambient.dispose();
    _timer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Size(
      _model.cols * kCell,
      (_model.rows + _topMargin + _bottomMargin) * kCell,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Material(
        color: Colors.black,
        child: FadeTransition(
          opacity: _steppedFade,
          child: Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: CustomPaint(
                painter: HourglassPainter(
                  model: _model,
                  palette: _palette,
                  timer: _timer,
                  flip: _flip,
                  pulse: const AlwaysStoppedAnimation<double>(0),
                  finishBurst: const AlwaysStoppedAnimation<double>(0),
                  landBurst: const AlwaysStoppedAnimation<double>(0),
                  nudge: const AlwaysStoppedAnimation<double>(0),
                  ambient: _ambient,
                  topMarginCells: _topMargin,
                  bottomMarginCells: _bottomMargin,
                  direction: 1,
                  repaint: _flip,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quantises a fade to a handful of palette steps instead of a smooth alpha
/// ramp, matching the stepped fades of a 16-bit console.
class _SteppedAnimation extends Animation<double>
    with AnimationWithParentMixin<double> {
  _SteppedAnimation(this.parent, this.steps);

  @override
  final Animation<double> parent;
  final int steps;

  @override
  double get value => (parent.value * steps).round() / steps;
}
