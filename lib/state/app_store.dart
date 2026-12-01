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
  int _revision = 0;
  bool _discardStored = false;
  bool _clearTodayPending = false;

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
    final revision = _revision;
    final data = await _read();
    if (_disposed) return;
    if (data != null && !_discardStored) {
      if (revision == _revision) {
        _settings = data.settings;
        _lastDuration = data.lastDuration;
        _sessions
          ..clear()
          ..addAll(data.sessions);
        if (!timer.hasStarted) timer.setDuration(_lastDuration);
      } else {
        // A timer may have completed while storage was loading. Recover the
        // old history without overwriting anything the user changed.
        final known = _sessions.map((session) => session.id).toSet();
        _sessions.addAll(
          data.sessions.where((session) => !known.contains(session.id)),
        );
        _sessions.sort((a, b) => b.endedAt.compareTo(a.endedAt));
      }
    }
    if (_clearTodayPending) {
      final now = DateTime.now();
      _sessions.removeWhere((s) => sameDay(s.endedAt.toLocal(), now));
      _clearTodayPending = false;
    }
    if (_prefs != null && (revision != _revision || _discardStored)) {
      // Persist actions that happened before storage finished opening.
      unawaited(_save());
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _load() async {
    final data = await _read();
    if (data != null) {
      _settings = data.settings;
      _sessions
        ..clear()
        ..addAll(data.sessions);
      _lastDuration = data.lastDuration;
    }
    _loaded = true;
  }

  Future<_StoredData?> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final raw = prefs.getString(_storageKey);
      if (raw == null) return null;
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      var settings = const AppSettings();
      if (map['settings'] is Map) {
        settings = AppSettings.fromJson(
          Map<String, dynamic>.from(map['settings'] as Map),
        );
      }
      final sessions = <TimerRecord>[];
      final rawSessions = map['sessions'];
      if (rawSessions is List) {
        for (final item in rawSessions) {
          final parsed = TimerRecord.tryParse(item);
          if (parsed != null) sessions.add(parsed);
        }
      }
      sessions.sort((a, b) => b.endedAt.compareTo(a.endedAt));
      var lastDuration = 0;
      final last = map['lastDuration'];
      if (last is int) lastDuration = last.clamp(0, kMaxTimerSeconds);
      return _StoredData(settings, sessions, lastDuration);
    } catch (_) {
      // A corrupt store must never stop the app from opening. Start clean.
      return null;
    }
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
    _revision++;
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
    _revision++;
    timer.setDuration(safe);
    _lastDuration = safe;
    unawaited(_save());
    notifyListeners();
  }

  void updateSettings(AppSettings next) {
    _revision++;
    _settings = next;
    unawaited(_save());
    notifyListeners();
  }

  void clearToday() {
    final now = DateTime.now();
    _revision++;
    _clearTodayPending = !_loaded;
    _sessions.removeWhere((s) => sameDay(s.endedAt.toLocal(), now));
    unawaited(_save());
    notifyListeners();
  }

  void deleteAllData() {
    _revision++;
    _discardStored = true;
    _clearTodayPending = false;
    timer.setDuration(0);
    _lastDuration = 0;
    _settings = const AppSettings();
    _sessions.clear();
    unawaited(_save());
    notifyListeners();
  }

  void restore(BackupPayload backup) {
    _revision++;
    _discardStored = true;
    _clearTodayPending = false;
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

class _StoredData {
  const _StoredData(this.settings, this.sessions, this.lastDuration);

  final AppSettings settings;
  final List<TimerRecord> sessions;
  final int lastDuration;
}
