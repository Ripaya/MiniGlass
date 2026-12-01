import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../state/app_store.dart';
import '../state/models.dart';
import '../state/stats.dart';
import 'dialogs.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late DateTime _weekStart = weekStart(DateTime.now());
  late DateTime _monthAnchor = monthStart(DateTime.now());
  int? _selectedDay;

  DateTime get _currentWeekStart => weekStart(DateTime.now());

  void _shiftWeek(int direction) {
    final base = _weekStart;
    final next = DateTime(
      base.year,
      base.month,
      base.day + 7 * direction,
    );
    setState(() {
      _weekStart = next.isAfter(_currentWeekStart)
          ? _currentWeekStart
          : next;
      _selectedDay = null;
    });
  }

  void _shiftMonth(int direction) {
    final next = DateTime(_monthAnchor.year, _monthAnchor.month + direction);
    final current = monthStart(DateTime.now());
    setState(() {
      _monthAnchor = next.isAfter(current) ? current : next;
    });
  }

  Future<void> _clearToday() async {
    final p = context.palette;
    final confirmed = await showPixelConfirm(
      context,
      title: 'CLEAR TODAY',
      message:
          'DELETE EVERY TIMER RUN THAT ENDED TODAY? THIS CANNOT BE UNDONE.',
      confirmLabel: 'CLEAR',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    widget.store.clearToday();
    showPixelToast(context, 'TODAY\'S HISTORY CLEARED', palette: p);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final now = DateTime.now();
        final sessions = widget.store.sessions;
        final weekValues = weekTotals(sessions, _weekStart);
        final month = monthTotals(sessions, _monthAnchor);
        final todayTotal = totalOnDay(sessions, now);
        final todayCount = sessions
            .where((s) => sameDay(s.endedAt.toLocal(), now))
            .length;
        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PixelSectionTitle(title: 'STATS', palette: p),
                const SizedBox(height: 16),
                _TodayPanel(palette: p, total: todayTotal, now: now),
                const SizedBox(height: 16),
                _WeekPanel(
                  palette: p,
                  weekStart: _weekStart,
                  values: weekValues,
                  selected: _selectedDay,
                  onSelect: (index) {
                    setState(() => _selectedDay = index);
                  },
                  canForward: _weekStart.isBefore(_currentWeekStart),
                  onShift: _shiftWeek,
                ),
                const SizedBox(height: 16),
                _MonthPanel(
                  palette: p,
                  anchor: _monthAnchor,
                  totals: month,
                  now: now,
                  canForward:
                      monthStart(now).isAfter(monthStart(_monthAnchor)),
                  onShift: _shiftMonth,
                ),
                const SizedBox(height: 16),
                _HistoryPanel(
                  palette: p,
                  sessions: sessions,
                  now: now,
                  todayCount: todayCount,
                  onClearToday: _clearToday,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TodayPanel extends StatelessWidget {
  const _TodayPanel({
    required this.palette,
    required this.total,
    required this.now,
  });

  final PixelPalette palette;
  final int total;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return PixelPanel(
      palette: palette,
      fill: palette.panel,
      border: palette.outline,
      shadow: palette.shadow,
      shadowOffset: const Offset(2, 2),
      radiusCells: 2,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: PixelIcon(
              PixelIcons.clock,
              color: palette.accent,
              cell: kCell,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PixelText(
                      'TODAY',
                      color: palette.textDim,
                      font: PixelFont.tiny,
                    ),
                    const Spacer(),
                    PixelText(
                      shortDate(now),
                      color: palette.textFaint,
                      font: PixelFont.tiny,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                PixelText(
                  formatHms(total),
                  color: palette.text,
                  font: PixelFont.large,
                  shadowColor: palette.outlineDim,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekPanel extends StatelessWidget {
  const _WeekPanel({
    required this.palette,
    required this.weekStart,
    required this.values,
    required this.selected,
    required this.onSelect,
    required this.canForward,
    required this.onShift,
  });

  final PixelPalette palette;
  final DateTime weekStart;
  final List<int> values;
  final int? selected;
  final ValueChanged<int> onSelect;
  final bool canForward;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final scale = niceScaleMax(values.fold(0, (a, b) => a > b ? a : b));
    final readout = selected == null
        ? 'TAP A BAR FOR EXACT TIME'
        : '${weekdayShort[selected!]}  ${formatHms(values[selected!])}';
    return PixelPanel(
      palette: palette,
      fill: palette.panel,
      border: palette.outline,
      shadow: palette.shadow,
      shadowOffset: const Offset(2, 2),
      radiusCells: 2,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PixelText(
                  'WEEK',
                  color: palette.text,
                  font: PixelFont.large,
                  shadowColor: palette.outlineDim,
                ),
              ),
              PixelIconButton(
                icon: PixelIcons.arrowLeft,
                onPressed: () => onShift(-1),
                palette: palette,
                size: 44,
                tooltip: 'Previous week',
              ),
              const SizedBox(width: 8),
              PixelIconButton(
                icon: PixelIcons.arrowRight,
                onPressed: canForward ? () => onShift(1) : null,
                palette: palette,
                size: 44,
                tooltip: 'Next week',
              ),
            ],
          ),
          const SizedBox(height: 6),
          PixelText(
            weekRangeLabel(weekStart),
            color: palette.textFaint,
            font: PixelFont.tiny,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 20,
            child: Align(
              alignment: Alignment.centerLeft,
              child: PixelText(
                readout,
                color: selected == null ? palette.textFaint : palette.accent,
                font: PixelFont.tiny,
              ),
            ),
          ),
          SizedBox(
            height: 190,
            child: _WeekChart(
              palette: palette,
              values: values,
              scaleMax: scale,
              selected: selected,
              onSelect: onSelect,
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 64),
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      children: [
                        PixelText(
                          weekdayShort[i].substring(0, 1),
                          color: selected == i
                              ? palette.accent
                              : palette.textDim,
                          font: PixelFont.tiny,
                        ),
                        const SizedBox(height: 3),
                        PixelText(
                          two(DateTime(
                            weekStart.year,
                            weekStart.month,
                            weekStart.day + i,
                          ).day),
                          color: selected == i
                              ? palette.accent
                              : palette.textFaint,
                          font: PixelFont.tiny,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.palette,
    required this.values,
    required this.scaleMax,
    required this.selected,
    required this.onSelect,
  });

  final PixelPalette palette;
  final List<int> values;
  final int scaleMax;
  final int? selected;
  final ValueChanged<int> onSelect;

  void _selectAt(double dx, double width) {
    if (width <= 0) return;
    final index = (dx / (width / 7)).floor().clamp(0, 6).toInt();
    if (index != selected) onSelect(index);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 64,
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, right: 4),
                  child: PixelText(
                    axisLabel(scaleMax),
                    color: palette.textFaint,
                    font: PixelFont.tiny,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: PixelText(
                    axisLabel(scaleMax ~/ 2),
                    color: palette.textFaint,
                    font: PixelFont.tiny,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2, right: 4),
                  child: PixelText(
                    '0',
                    color: palette.textFaint,
                    font: PixelFont.tiny,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) =>
                    _selectAt(details.localPosition.dx, constraints.maxWidth),
                onHorizontalDragStart: (details) =>
                    _selectAt(details.localPosition.dx, constraints.maxWidth),
                onHorizontalDragUpdate: (details) =>
                    _selectAt(details.localPosition.dx, constraints.maxWidth),
                child: CustomPaint(
                  painter: _WeekBarPainter(
                    values: values,
                    scaleMax: scaleMax,
                    palette: palette,
                    selected: selected,
                  ),
                  child: const SizedBox.expand(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _WeekBarPainter extends CustomPainter {
  _WeekBarPainter({
    required this.values,
    required this.scaleMax,
    required this.palette,
    required this.selected,
  });

  final List<int> values;
  final int scaleMax;
  final PixelPalette palette;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final paint = Paint()..isAntiAlias = false;
    final cellsX = (size.width / kCell).floor();
    final cellsY = (size.height / kCell).floor();
    if (cellsX <= 0 || cellsY <= 0) return;
    final topCell = 2;
    final bottomCell = cellsY - 2;
    final plotCells = bottomCell - topCell;
    if (plotCells <= 0) return;

    final gridColor = palette.outlineDim;
    for (final row in <int>[topCell, topCell + plotCells ~/ 2, bottomCell]) {
      paint.color = gridColor;
      for (var x = 0; x < cellsX; x += 3) {
        canvas.drawRect(
          Rect.fromLTWH(x * kCell, row * kCell, kCell, kCell),
          paint,
        );
      }
    }

    final slot = size.width / 7;
    final slotCells = slot / kCell;
    final barCells = (slotCells * 0.55).floor().clamp(3, 6).toInt();
    final base = bottomCell * kCell;

    for (var i = 0; i < 7; i++) {
      final value = values[i];
      final isSelected = selected == i;
      final mainColor =
          isSelected ? palette.highlight : palette.sandAlt;
      final altColor = Color.lerp(
        mainColor,
        palette.panel,
        isSelected ? 0.32 : 0.22,
      )!;
      final startCell =
          ((i + 0.5) * slotCells - barCells / 2).round().clamp(0, cellsX).toInt();
      final ratio = scaleMax <= 0 ? 0.0 : (value / scaleMax).clamp(0.0, 1.0);
      var heightCells = (ratio * plotCells).round();
      if (value > 0 && heightCells < 1) heightCells = 1;
      if (value <= 0) {
        paint.color = gridColor;
        canvas.drawRect(
          Rect.fromLTWH(
            startCell * kCell,
            base - kCell,
            barCells * kCell,
            kCell,
          ),
          paint,
        );
        continue;
      }
      for (var row = 0; row < heightCells; row++) {
        final yCell = bottomCell - row - 1;
        for (var col = 0; col < barCells; col++) {
          final xCell = startCell + col;
          if (xCell < 0 || xCell >= cellsX) continue;
          paint.color =
              ((row + col) % 3 == 0) ? altColor : mainColor;
          canvas.drawRect(
            Rect.fromLTWH(
              xCell * kCell,
              yCell * kCell,
              kCell,
              kCell,
            ),
            paint,
          );
        }
      }
      if (isSelected) {
        paint.color = palette.accent;
        canvas.drawRect(
          Rect.fromLTWH(
            startCell * kCell,
            (bottomCell + 1) * kCell,
            barCells * kCell,
            kCell,
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeekBarPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.scaleMax != scaleMax ||
        oldDelegate.palette != palette ||
        oldDelegate.selected != selected;
  }
}

class _MonthPanel extends StatelessWidget {
  const _MonthPanel({
    required this.palette,
    required this.anchor,
    required this.totals,
    required this.now,
    required this.canForward,
    required this.onShift,
  });

  final PixelPalette palette;
  final DateTime anchor;
  final List<int> totals;
  final DateTime now;
  final bool canForward;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final first = monthStart(anchor);
    final last = DateTime(
      first.year,
      first.month,
      monthDays(first.year, first.month),
    );
    final leading = first.weekday - DateTime.monday;
    final weeks = ((leading + last.day) / 7).ceil();
    final maxSeconds = totals.fold<int>(0, (a, b) => a > b ? a : b);
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return PixelPanel(
      palette: palette,
      fill: palette.panel,
      border: palette.outline,
      shadow: palette.shadow,
      shadowOffset: const Offset(2, 2),
      radiusCells: 2,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: PixelText(
                  monthLabel(anchor),
                  color: palette.text,
                  font: PixelFont.large,
                  shadowColor: palette.outlineDim,
                ),
              ),
              PixelIconButton(
                icon: PixelIcons.arrowLeft,
                onPressed: () => onShift(-1),
                palette: palette,
                size: 44,
                tooltip: 'Previous month',
              ),
              const SizedBox(width: 8),
              PixelIconButton(
                icon: PixelIcons.arrowRight,
                onPressed: canForward ? () => onShift(1) : null,
                palette: palette,
                size: 44,
                tooltip: 'Next month',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var row = 0; row < 7; row++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          child: PixelText(
                            letters[row],
                            color: palette.textFaint,
                            font: PixelFont.tiny,
                          ),
                        ),
                        const SizedBox(width: 4),
                        for (var col = 0; col < weeks; col++)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _HeatCell(
                              palette: palette,
                              level: _levelFor(
                                DateTime(
                                  first.year,
                                  first.month,
                                  first.day + col * 7 + row - leading,
                                ),
                                first,
                                last,
                                maxSeconds,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _levelFor(
    DateTime date,
    DateTime first,
    DateTime last,
    int maxSeconds,
  ) {
    if (date.isBefore(first) || date.isAfter(last)) return -1;
    final seconds = totals[date.day - 1];
    return heatLevel(seconds, maxSeconds);
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({required this.palette, required this.level});

  final PixelPalette palette;
  final int level;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 5 * kCell,
      height: 5 * kCell,
      child: CustomPaint(
        painter: _HeatCellPainter(palette: palette, level: level),
      ),
    );
  }
}

class _HeatCellPainter extends CustomPainter {
  _HeatCellPainter({required this.palette, required this.level});

  final PixelPalette palette;
  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    if (level < 0) return;
    final base = level == 0
        ? palette.panelAlt
        : Color.lerp(
            palette.panelAlt,
            palette.accent,
            <double>[0, 0.28, 0.5, 0.75, 1.0][level.clamp(0, 4).toInt()],
          )!;
    final paint = Paint()..isAntiAlias = false;
    final cellsX = (size.width / kCell).floor();
    final cellsY = (size.height / kCell).floor();
    paint.color = base;
    canvas.drawRect(Offset.zero & size, paint);
    if (level == 0) {
      paint.color = Color.lerp(base, palette.bg, 0.45)!;
      canvas.drawRect(
        Rect.fromLTWH(0, (cellsY - 1) * kCell, size.width, kCell),
        paint,
      );
      paint.color = Color.lerp(base, palette.textFaint, 0.12)!;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, kCell),
        paint,
      );
      return;
    }
    paint.color = Color.lerp(base, palette.text, 0.22)!;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cellsX * kCell, kCell),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, kCell, cellsY * kCell),
      paint,
    );
    paint.color = Color.lerp(base, palette.bg, 0.32)!;
    canvas.drawRect(
      Rect.fromLTWH(0, (cellsY - 1) * kCell, cellsX * kCell, kCell),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        (cellsX - 1) * kCell,
        0,
        kCell,
        cellsY * kCell,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _HeatCellPainter oldDelegate) {
    return oldDelegate.level != level || oldDelegate.palette != palette;
  }
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({
    required this.palette,
    required this.sessions,
    required this.now,
    required this.todayCount,
    required this.onClearToday,
  });

  final PixelPalette palette;
  final List<TimerRecord> sessions;
  final DateTime now;
  final int todayCount;
  final VoidCallback onClearToday;

  @override
  Widget build(BuildContext context) {
    final recent = sessions.take(20).toList();
    return PixelPanel(
      palette: palette,
      fill: palette.panel,
      border: palette.outline,
      shadow: palette.shadow,
      shadowOffset: const Offset(2, 2),
      radiusCells: 2,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelText(
            'RECENT',
            color: palette.text,
            font: PixelFont.large,
            shadowColor: palette.outlineDim,
          ),
          const SizedBox(height: 8),
          PixelDivider(color: palette.outlineDim, gap: 1),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: PixelText(
                  'NO TIMER RUNS YET',
                  color: palette.textFaint,
                  font: PixelFont.tiny,
                ),
              ),
            )
          else
            for (var i = 0; i < recent.length; i++) ...[
              if (i > 0) PixelDivider(color: palette.outlineDim, gap: 1),
              _HistoryRow(
                palette: palette,
                record: recent[i],
                now: now,
              ),
            ],
          if (todayCount > 0) ...[
            const SizedBox(height: 12),
            PixelButton(
              label: 'CLEAR TODAY',
              icon: PixelIcons.trash,
              onPressed: onClearToday,
              palette: palette,
              danger: true,
              height: 48,
              expand: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.palette,
    required this.record,
    required this.now,
  });

  final PixelPalette palette;
  final TimerRecord record;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final local = record.endedAt.toLocal();
    final isToday = sameDay(local, now);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 2 * kCell,
            height: 2 * kCell,
            color: isToday ? palette.accent : palette.outlineDim,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PixelText(
                      historyDateLabel(local, now),
                      color: isToday ? palette.accent : palette.textDim,
                      font: PixelFont.tiny,
                    ),
                    const Spacer(),
                    PixelText(
                      formatCompact(record.seconds),
                      color: palette.text,
                      font: PixelFont.tiny,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                PixelText(
                  '${two(local.hour)}:${two(local.minute)}',
                  color: palette.textFaint,
                  font: PixelFont.tiny,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
