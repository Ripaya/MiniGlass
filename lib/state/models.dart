import 'dart:convert';
import 'dart:math';

enum AppThemeMode { dark, light, system }

enum PaletteStyle { monochrome, nothing }

const int kMaxTimerSeconds = 99 * 3600 + 59 * 60 + 59;

String two(int n) => n.toString().padLeft(2, '0');

String formatHms(int totalSeconds) {
  final s = totalSeconds.clamp(0, kMaxTimerSeconds);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  return '${two(h)}:${two(m)}:${two(sec)}';
}

String formatCompact(int totalSeconds) {
  if (totalSeconds <= 0) return '0M';
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  if (h > 0) {
    return m > 0 ? '${h}H ${m}M' : '${h}H';
  }
  if (m > 0) return '${m}M';
  return '${totalSeconds}S';
}

DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Accepts loose hour/minute/second fields and normalises them into the
/// timer's canonical range. Minutes above 59 roll into hours, for example
/// 0h 90m 0s becomes 1h 30m 0s.
int clampTimerSeconds(int hours, int minutes, int seconds) {
  final h = hours.clamp(0, 99);
  final m = minutes.clamp(0, 99);
  final s = seconds.clamp(0, 99);
  return (h * 3600 + m * 60 + s).clamp(0, kMaxTimerSeconds);
}

DateTime weekStart(DateTime d) {
  final day = dayStart(d);
  // Calendar arithmetic, not Duration subtraction: a week that crosses a
  // daylight-saving change is still seven local midnights apart.
  return DateTime(day.year, day.month, day.day - (day.weekday - 1));
}

DateTime monthStart(DateTime d) => DateTime(d.year, d.month, 1);

int monthDays(int year, int month) => DateTime(year, month + 1, 0).day;

class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.oledDark = true,
    this.palette = PaletteStyle.monochrome,
  });

  final AppThemeMode themeMode;
  final bool oledDark;
  final PaletteStyle palette;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    bool? oledDark,
    PaletteStyle? palette,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      oledDark: oledDark ?? this.oledDark,
      palette: palette ?? this.palette,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'oledDark': oledDark,
        'palette': palette.name,
      };

  factory AppSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const AppSettings();
    AppThemeMode mode = AppThemeMode.system;
    final rawMode = json['themeMode'];
    if (rawMode is String) {
      mode = AppThemeMode.values.firstWhere(
        (e) => e.name == rawMode,
        orElse: () => AppThemeMode.system,
      );
    }
    PaletteStyle style = PaletteStyle.monochrome;
    final rawPalette = json['palette'];
    if (rawPalette is String) {
      style = PaletteStyle.values.firstWhere(
        (e) => e.name == rawPalette,
        orElse: () => PaletteStyle.monochrome,
      );
    }
    return AppSettings(
      themeMode: mode,
      oledDark: json['oledDark'] is bool ? json['oledDark'] as bool : true,
      palette: style,
    );
  }
}

class TimerRecord {
  const TimerRecord({
    required this.id,
    required this.seconds,
    required this.startedAt,
    required this.endedAt,
  });

  final String id;
  final int seconds;
  final DateTime startedAt;
  final DateTime endedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'seconds': seconds,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
      };

  static TimerRecord? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final seconds = raw['seconds'];
    final started = DateTime.tryParse('${raw['startedAt'] ?? ''}');
    final ended = DateTime.tryParse('${raw['endedAt'] ?? ''}');
    if (seconds is! int || seconds <= 0 || started == null || ended == null) {
      return null;
    }
    final id = raw['id'];
    return TimerRecord(
      id: id is String && id.isNotEmpty
          ? id
          : '${started.microsecondsSinceEpoch}-${Random().nextInt(1 << 20)}',
      seconds: min(seconds, kMaxTimerSeconds),
      startedAt: started,
      endedAt: ended,
    );
  }
}

/// A backup file payload. Kept deliberately small and versioned so a later
/// release can migrate older backups.
class BackupPayload {
  const BackupPayload({
    required this.settings,
    required this.sessions,
    required this.exportedAt,
  });

  final AppSettings settings;
  final List<TimerRecord> sessions;
  final DateTime exportedAt;

  Map<String, dynamic> toJson() => {
        'app': 'ripe.mini.glass',
        'name': 'MiniGlass',
        'version': 1,
        'exportedAt': exportedAt.toIso8601String(),
        'settings': settings.toJson(),
        'sessions': sessions.map((e) => e.toJson()).toList(),
      };

  static BackupPayload? tryParse(String source) {
    try {
      final raw = jsonDecode(source);
      if (raw is! Map) return null;
      if (raw['app'] != 'ripe.mini.glass') return null;
      final exported = DateTime.tryParse('${raw['exportedAt'] ?? ''}') ?? DateTime.now();
      final settings = raw['settings'] is Map
          ? AppSettings.fromJson(Map<String, dynamic>.from(raw['settings'] as Map))
          : const AppSettings();
      final sessions = <TimerRecord>[];
      final rawSessions = raw['sessions'];
      if (rawSessions is List) {
        for (final item in rawSessions) {
          final parsed = TimerRecord.tryParse(item);
          if (parsed != null) sessions.add(parsed);
        }
      }
      sessions.sort((a, b) => b.endedAt.compareTo(a.endedAt));
      return BackupPayload(
        settings: settings,
        sessions: sessions,
        exportedAt: exported,
      );
    } catch (_) {
      return null;
    }
  }
}
