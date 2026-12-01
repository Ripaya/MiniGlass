import 'dart:async';

import 'package:flutter/foundation.dart';

import 'models.dart';

enum TimerStatus { idle, running, paused, finished }

typedef TimerCompleted = void Function(
    int seconds, DateTime startedAt, DateTime endedAt);

class TimerController extends ChangeNotifier {
  TimerController({this.onCompleted, int initialSeconds = 0})
      : _totalSeconds = initialSeconds.clamp(0, kMaxTimerSeconds) {
    secondsLeft.value = _totalSeconds;
  }

  final TimerCompleted? onCompleted;

  /// Continuous 0..1 drain progress. Kept in its own notifier so a repainting
  /// hourglass never rebuilds the rest of the app.
  final ValueNotifier<double> progress = ValueNotifier<double>(0);
  final ValueNotifier<int> secondsLeft = ValueNotifier<int>(0);

  TimerStatus _status = TimerStatus.idle;
  int _totalSeconds = 0;
  DateTime? _startedAt;
  DateTime? _endAt;
  Duration _pausedRemaining = Duration.zero;
  Timer? _heartbeat;
  bool _flipHeld = false;
  Duration _heldRemaining = Duration.zero;
  bool _disposed = false;

  TimerStatus get status => _status;
  int get totalSeconds => _totalSeconds;
  bool get hasTime => _totalSeconds > 0;
  bool get isRunning => _status == TimerStatus.running;
  bool get isPaused => _status == TimerStatus.paused;
  bool get hasStarted => _status != TimerStatus.idle;
  DateTime? get startedAt => _startedAt;

  void setDuration(int seconds) {
    _cancelHeartbeat();
    _flipHeld = false;
    _status = TimerStatus.idle;
    _totalSeconds = seconds.clamp(0, kMaxTimerSeconds);
    _startedAt = null;
    _endAt = null;
    _pausedRemaining = Duration.zero;
    progress.value = 0;
    secondsLeft.value = _totalSeconds;
    notifyListeners();
  }

  bool startFresh() {
    if (_totalSeconds <= 0) {
      setDuration(0);
      return false;
    }
    _cancelHeartbeat();
    _flipHeld = false;
    final now = DateTime.now();
    _status = TimerStatus.running;
    _startedAt = now;
    _endAt = now.add(Duration(seconds: _totalSeconds));
    _pausedRemaining = Duration.zero;
    progress.value = 0;
    secondsLeft.value = _totalSeconds;
    _startHeartbeat();
    notifyListeners();
    return true;
  }

  void pause() {
    if (_status != TimerStatus.running) return;
    final now = DateTime.now();
    final remaining = _endAt?.difference(now) ?? _pausedRemaining;
    if (remaining <= Duration.zero) {
      _finish();
      return;
    }
    _cancelHeartbeat();
    _pausedRemaining = remaining;
    _status = TimerStatus.paused;
    secondsLeft.value = _ceilSeconds(remaining);
    progress.value = _progressForRemaining(remaining);
    notifyListeners();
  }

  void resume() {
    if (_status != TimerStatus.paused) return;
    if (_pausedRemaining <= Duration.zero) {
      _finish();
      return;
    }
    final now = DateTime.now();
    _endAt = now.add(_pausedRemaining);
    _status = TimerStatus.running;
    _startHeartbeat();
    notifyListeners();
  }

  void togglePause() {
    if (_status == TimerStatus.running) {
      pause();
    } else if (_status == TimerStatus.paused) {
      resume();
    }
  }

  void reset() {
    _cancelHeartbeat();
    _flipHeld = false;
    _status = TimerStatus.idle;
    _startedAt = null;
    _endAt = null;
    _pausedRemaining = Duration.zero;
    progress.value = 0;
    secondsLeft.value = _totalSeconds;
    notifyListeners();
  }

  /// Freezes a running timer while the user drags the hourglass. State stays
  /// "running" so the capsule does not flicker between pause and play while
  /// the glass is mid-air.
  void holdForFlip() {
    if (_status != TimerStatus.running || _flipHeld) return;
    final remaining = _endAt?.difference(DateTime.now()) ?? Duration.zero;
    if (remaining <= Duration.zero) {
      _finish();
      return;
    }
    _heldRemaining = remaining;
    _flipHeld = true;
    _cancelHeartbeat();
  }

  void cancelFlipHold() {
    if (!_flipHeld) return;
    _flipHeld = false;
    if (_status == TimerStatus.running) {
      _endAt = DateTime.now().add(_heldRemaining);
      _startHeartbeat();
    }
  }

  void startFreshAfterFlip() {
    _flipHeld = false;
    startFresh();
  }

  void syncNow() {
    if (_status == TimerStatus.running) _tick();
  }

  void _startHeartbeat() {
    _cancelHeartbeat();
    _heartbeat = Timer.periodic(const Duration(milliseconds: 33), (_) => _tick());
    _tick();
  }

  void _cancelHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat = null;
  }

  void _tick() {
    if (_status != TimerStatus.running || _endAt == null || _flipHeld) return;
    final remaining = _endAt!.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      _finish();
      return;
    }
    final nextProgress = _progressForRemaining(remaining);
    if ((progress.value - nextProgress).abs() > 0.00001) {
      progress.value = nextProgress;
    }
    final seconds = _ceilSeconds(remaining);
    if (secondsLeft.value != seconds) {
      secondsLeft.value = seconds;
    }
  }

  int _ceilSeconds(Duration d) {
    if (d <= Duration.zero) return 0;
    return (d.inMilliseconds / 1000).ceil().clamp(0, kMaxTimerSeconds);
  }

  double _progressForRemaining(Duration remaining) {
    if (_totalSeconds <= 0) return 0;
    final totalMs = _totalSeconds * 1000;
    return (1 - remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  void _finish() {
    _cancelHeartbeat();
    final ended = _endAt ?? DateTime.now();
    final started = _startedAt ?? ended;
    _status = TimerStatus.finished;
    _flipHeld = false;
    _pausedRemaining = Duration.zero;
    progress.value = 1;
    secondsLeft.value = 0;
    notifyListeners();
    onCompleted?.call(_totalSeconds, started, ended);
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelHeartbeat();
    progress.dispose();
    secondsLeft.dispose();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }
}
