import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:glass/state/models.dart';
import 'package:glass/state/stats.dart';

void main() {
  group('time formatting', () {
    test('pads every field to two digits', () {
      expect(formatHms(0), '00:00:00');
      expect(formatHms(59), '00:00:59');
      expect(formatHms(60), '00:01:00');
      expect(formatHms(3661), '01:01:01');
      expect(formatHms(kMaxTimerSeconds), '99:59:59');
    });

    test('90 minutes normalises to 01:30:00', () {
      expect(clampTimerSeconds(0, 90, 0), 5400);
      expect(formatHms(clampTimerSeconds(0, 90, 0)), '01:30:00');
      expect(formatHms(clampTimerSeconds(1, 90, 30)), '02:30:30');
    });

    test('clamps out-of-range fields into the supported window', () {
      expect(clampTimerSeconds(-3, -1, -9), 0);
      expect(clampTimerSeconds(100, 0, 0), 99 * 3600);
      expect(clampTimerSeconds(99, 99, 99), kMaxTimerSeconds);
    });

    test('compact labels keep hours and minutes readable', () {
      expect(formatCompact(0), '0M');
      expect(formatCompact(45), '45S');
      expect(formatCompact(600), '10M');
      expect(formatCompact(3600), '1H');
      expect(formatCompact(5400), '1H 30M');
    });
  });

  group('calendar helpers', () {
    test('week starts on Monday', () {
      expect(weekStart(DateTime(2026, 12, 1)), DateTime(2026, 11, 30));
      expect(weekStart(DateTime(2026, 11, 29)), DateTime(2026, 11, 23));
      expect(weekStart(DateTime(2026, 11, 30)), DateTime(2026, 11, 30));
    });

    test('month lengths handle leap years', () {
      expect(monthDays(2024, 2), 29);
      expect(monthDays(2025, 2), 28);
      expect(monthDays(2026, 12), 31);
    });
  });

  group('stats', () {
    TimerRecord record(int seconds, DateTime endedAt) => TimerRecord(
          id: '$seconds-${endedAt.microsecondsSinceEpoch}',
          seconds: seconds,
          startedAt: endedAt.subtract(Duration(seconds: seconds)),
          endedAt: endedAt,
        );

    test('daily, weekly and monthly totals line up', () {
      final records = [
        record(600, DateTime(2026, 12, 1, 8)),
        record(900, DateTime(2026, 12, 1, 20)),
        record(300, DateTime(2026, 11, 30, 12)),
        record(120, DateTime(2026, 11, 1, 12)),
      ];
      final monday = DateTime(2026, 11, 30);
      final week = weekTotals(records, monday);
      expect(week[0], 300);
      expect(week[1], 1500);
      expect(totalOnDay(records, DateTime(2026, 12, 1)), 1500);
      final december = monthTotals(records, DateTime(2026, 12, 1));
      expect(december[0], 1500);
      expect(december.fold<int>(0, (a, b) => a + b), 1500);
    });

    test('heat levels scale against the busiest day', () {
      expect(heatLevel(0, 1000), 0);
      expect(heatLevel(100, 1000), 1);
      expect(heatLevel(400, 1000), 2);
      expect(heatLevel(700, 1000), 3);
      expect(heatLevel(1000, 1000), 4);
    });

    test('axis scale is rounded and never zero', () {
      expect(niceScaleMax(0), 3600);
      expect(niceScaleMax(1200), 1800);
      expect(niceScaleMax(4000), 5400);
      expect(axisLabel(0), '0');
      expect(axisLabel(600), '10M');
      expect(axisLabel(3600), '1H');
    });
  });

  group('settings and backups', () {
    test('settings round trip', () {
      const original = AppSettings(
        themeMode: AppThemeMode.light,
        oledDark: false,
        palette: PaletteStyle.nothing,
      );
      final parsed = AppSettings.fromJson(original.toJson());
      expect(parsed.themeMode, AppThemeMode.light);
      expect(parsed.oledDark, false);
      expect(parsed.palette, PaletteStyle.nothing);
    });

    test('backup round trip keeps sessions sorted newest first', () {
      final older = TimerRecord(
        id: 'a',
        seconds: 60,
        startedAt: DateTime(2026, 11, 30, 10),
        endedAt: DateTime(2026, 11, 30, 10, 1),
      );
      final newer = TimerRecord(
        id: 'b',
        seconds: 120,
        startedAt: DateTime(2026, 12, 1, 11),
        endedAt: DateTime(2026, 12, 1, 11, 2),
      );
      final backup = BackupPayload(
        settings: const AppSettings(),
        sessions: [older, newer],
        exportedAt: DateTime(2026, 12, 1, 12),
      );
      final parsed = BackupPayload.tryParse(
        const JsonEncoder().convert(backup.toJson()),
      );
      expect(parsed, isNotNull);
      expect(parsed!.sessions.length, 2);
      expect(parsed.sessions.first.id, 'b');
      expect(parsed.sessions.last.id, 'a');
      expect(parsed.settings.palette, PaletteStyle.monochrome);
    });

    test('backup rejects foreign or broken files', () {
      expect(BackupPayload.tryParse('not json'), isNull);
      expect(BackupPayload.tryParse('{}'), isNull);
      expect(
        BackupPayload.tryParse(
          '{"app":"other.app","settings":{},"sessions":[]}',
        ),
        isNull,
      );
    });
  });
}
