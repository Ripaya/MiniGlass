import 'models.dart';

int _calendarDayDistance(DateTime a, DateTime b) {
  final ua = DateTime.utc(a.year, a.month, a.day);
  final ub = DateTime.utc(b.year, b.month, b.day);
  return ua.difference(ub).inDays;
}

int totalOnDay(Iterable<TimerRecord> records, DateTime day) {
  var total = 0;
  for (final record in records) {
    if (sameDay(record.endedAt.toLocal(), day)) total += record.seconds;
  }
  return total;
}

List<int> weekTotals(Iterable<TimerRecord> records, DateTime start) {
  final result = List<int>.filled(7, 0);
  final monday = weekStart(start);
  for (final record in records) {
    final local = record.endedAt.toLocal();
    final diff = _calendarDayDistance(local, monday);
    if (diff >= 0 && diff < 7) {
      result[diff] += record.seconds;
    }
  }
  return result;
}

List<int> monthTotals(Iterable<TimerRecord> records, DateTime month) {
  final start = monthStart(month);
  final days = monthDays(start.year, start.month);
  final result = List<int>.filled(days, 0);
  for (final record in records) {
    final local = record.endedAt.toLocal();
    if (local.year == start.year && local.month == start.month) {
      result[local.day - 1] += record.seconds;
    }
  }
  return result;
}

/// Relative intensity for a heatmap cell. Zero means no work; 1..4 are the
/// palette's four filled tones.
int heatLevel(int seconds, int maxSeconds) {
  if (seconds <= 0) return 0;
  if (maxSeconds <= 0) return 1;
  final ratio = seconds / maxSeconds;
  if (ratio <= 0.25) return 1;
  if (ratio <= 0.5) return 2;
  if (ratio <= 0.75) return 3;
  return 4;
}

const List<String> weekdayShort = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
const List<String> monthShort = [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC'
];

String shortDate(DateTime d) => '${monthShort[d.month - 1]} ${two(d.day)}';

String weekRangeLabel(DateTime weekStartDate) {
  final start = weekStart(weekStartDate);
  final end = DateTime(start.year, start.month, start.day + 6);
  return '${shortDate(start)} - ${shortDate(end)}';
}

String monthLabel(DateTime d) => '${monthShort[d.month - 1]} ${d.year}';

String historyDateLabel(DateTime date, DateTime now) {
  final local = date.toLocal();
  if (sameDay(local, now)) return 'TODAY';
  return shortDate(local);
}

/// Compact labels for chart axes. Kept to four glyphs at most so the bitmap
/// font cannot collide with the plot area on narrow phones.
String axisLabel(int seconds) {
  if (seconds <= 0) return '0';
  final minutes = (seconds / 60).ceil();
  if (minutes < 60) return '${minutes}M';
  final hours = minutes ~/ 60;
  if (hours >= 10) return '${hours}H';
  final rest = minutes % 60;
  if (rest == 0) return '${hours}H';
  return '$hours:${two(rest)}';
}

/// Rounds the value axis up to a readable step. Never returns zero, so bars
/// and grid lines always have a stable scale.
int niceScaleMax(int maxSeconds) {
  if (maxSeconds <= 0) return 3600;
  final step = maxSeconds < 3600
      ? 900
      : maxSeconds < 10800
          ? 1800
          : maxSeconds < 28800
              ? 3600
              : 7200;
  return ((maxSeconds + step - 1) ~/ step) * step;
}
