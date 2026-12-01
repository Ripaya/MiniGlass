import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'timer_controller.dart';

class AppStore extends ChangeNotifier {
  AppStore._();

  static const String _storageKey = 'miniglass.data.v1';

  AppSettings _settings = const AppSettings();
  final List<TimerRecord> _sessions = [];
  int _lastDuration = 0;
  late final TimerController timer;
  SharedPreferences? _prefs;
  bool _loaded = false;
  bool _disposed = false;

  AppSettings get settings => _settings;
  List<TimerRecord> get sessions => List.unmodifiable(_sessions);
  int get lastDuration => _lastDuration;
  bool get loaded => _loaded;

  static Future<AppStore> create() async {
    final store = AppStore._();
    await store._load();
    store.timer = TimerController(
      initialSeconds: store._lastDuration,
      onCompleted: store._onTimerCompleted,
    );
    return store;
  }

  /// Starts the app immediately with safe defaults and hydrates preferences in
  /// the background. Platform storage must never be able to hold the first
  /// Flutter frame hostage behind a black native window.
  static AppStore bootstrap() {
    final store = AppStore._();
    store.timer = TimerController(onCompleted: store._onTimerCompleted);
    unawaited(store._hydrate());
    return store;
  }

  Future<void> _hydrate() async {
    await _load();
    if (!_disposed && !timer.hasStarted) {
      timer.setDuration(_lastDuration);
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs?.getString(_storageKey);
      if (raw != null) {
        final map = jsonDecode(raw);
        if (map is Map) {
          if (map['settings'] is Map) {
            _settings = AppSettings.fromJson(
              Map<String, dynamic>.from(map['settings'] as Map),
            );
          }
          final sessions = map['sessions'];
          if (sessions is List) {
            for (final item in sessions) {
              final parsed = TimerRecord.tryParse(item);
              if (parsed != null) _sessions.add(parsed);
            }
          }
          _sessions.sort((a, b) => b.endedAt.compareTo(a.endedAt));
          final last = map['lastDuration'];
          if (last is int) _lastDuration = last.clamp(0, kMaxTimerSeconds);
        }
      }
    } catch (_) {
      // A corrupt store must never stop the app from opening. Start clean.
      _settings = const AppSettings();
      _sessions.clear();
      _lastDuration = 0;
    }
    _loaded = true;
  }

  Future<void> _save() async {
    try {
      final payload = {
        'version': 1,
        'settings': _settings.toJson(),
        'sessions': _sessions.map((e) => e.toJson()).toList(),
        'lastDuration': _lastDuration,
      };
      await _prefs?.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Preferences are best-effort; the running session keeps working.
    }
  }

  void _onTimerCompleted(int seconds, DateTime startedAt, DateTime endedAt) {
    if (seconds <= 0) return;
    final id = '${endedAt.microsecondsSinceEpoch}-${Random().nextInt(1 << 24)}';
    _sessions.insert(
      0,
      TimerRecord(
        id: id,
        seconds: seconds,
        startedAt: startedAt,
        endedAt: endedAt,
      ),
    );
    unawaited(_save());
    notifyListeners();
  }

  void setTimerDuration(int seconds) {
    final safe = seconds.clamp(0, kMaxTimerSeconds);
    timer.setDuration(safe);
    _lastDuration = safe;
    unawaited(_save());
    notifyListeners();
  }

  void updateSettings(AppSettings next) {
    _settings = next;
    unawaited(_save());
    notifyListeners();
  }

  void clearToday() {
    final now = DateTime.now();
    _sessions.removeWhere((s) => sameDay(s.endedAt.toLocal(), now));
    unawaited(_save());
    notifyListeners();
  }

  void deleteAllData() {
    timer.setDuration(0);
    _lastDuration = 0;
    _settings = const AppSettings();
    _sessions.clear();
    unawaited(_save());
    notifyListeners();
  }

  void restore(BackupPayload backup) {
    timer.setDuration(0);
    _lastDuration = 0;
    _settings = backup.settings;
    _sessions
      ..clear()
      ..addAll(backup.sessions);
    _sessions.sort((a, b) => b.endedAt.compareTo(a.endedAt));
    unawaited(_save());
    notifyListeners();
  }

  BackupPayload createBackup() {
    return BackupPayload(
      settings: _settings,
      sessions: List.of(_sessions),
      exportedAt: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    timer.dispose();
    super.dispose();
  }
}
