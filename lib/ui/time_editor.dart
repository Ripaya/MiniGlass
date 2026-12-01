import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../state/models.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';

Future<int?> showTimeEditor(
  BuildContext context, {
  required int initialSeconds,
}) {
  final palette = context.palette;
  return showPixelDialog<int>(
    context: context,
    builder: (dialogContext) => TimeEditorDialog(
      palette: palette,
      initialSeconds: initialSeconds,
    ),
  );
}

class TimeEditorDialog extends StatefulWidget {
  const TimeEditorDialog({
    super.key,
    required this.palette,
    required this.initialSeconds,
  });

  final PixelPalette palette;
  final int initialSeconds;

  @override
  State<TimeEditorDialog> createState() => _TimeEditorDialogState();
}

class _TimeEditorDialogState extends State<TimeEditorDialog> {
  late final List<String> _fields;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    final total = widget.initialSeconds.clamp(0, kMaxTimerSeconds);
    _fields = [
      _pad(total ~/ 3600),
      _pad((total % 3600) ~/ 60),
      _pad(total % 60),
    ];
  }

  static String _pad(int value) => value.toString().padLeft(2, '0');

  int _valueAt(int index) => int.tryParse(_fields[index]) ?? 0;

  int get _totalSeconds {
    final h = _valueAt(0);
    final m = _valueAt(1);
    final s = _valueAt(2);
    return clampTimerSeconds(h, m, s);
  }

  void _select(int index) {
    setState(() => _selected = index);
  }

  void _digit(int digit) {
    final current = _fields[_selected];
    String next;
    if (current.length >= 2) {
      next = '$digit';
    } else if (current == '0') {
      next = '$digit';
    } else {
      next = '$current$digit';
    }
    setState(() {
      _fields[_selected] = next;
      if (next.length >= 2 && _selected < 2) {
        _selected++;
      }
    });
  }

  void _backspace() {
    final current = _fields[_selected];
    setState(() {
      if (current.length > 1) {
        _fields[_selected] = current.substring(0, current.length - 1);
      } else {
        _fields[_selected] = '0';
      }
    });
  }

  void _clear() {
    setState(() {
      for (var i = 0; i < 3; i++) {
        _fields[i] = '00';
      }
      _selected = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return PixelDialogFrame(
      title: 'SET TIME',
      palette: p,
      onClose: () => Navigator.of(context).pop(),
      actions: Row(
        children: [
          Expanded(
            child: PixelButton(
              label: 'CANCEL',
              onPressed: () => Navigator.of(context).pop(),
              palette: p,
              height: 48,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PixelButton(
              label: 'SET',
              onPressed: () => Navigator.of(context).pop(_totalSeconds),
              palette: p,
              fill: p.accent,
              foreground: p.accentInk,
              height: 48,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _field(0, 'HH', p),
              const SizedBox(width: 8),
              _field(1, 'MM', p),
              const SizedBox(width: 8),
              _field(2, 'SS', p),
            ],
          ),
          const SizedBox(height: 12),
          PixelPanel(
            palette: p,
            fill: p.panelAlt,
            border: p.outlineDim,
            shadow: null,
            borderCells: 1,
            radiusCells: 1,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(
                  'NORMALIZED',
                  color: p.textFaint,
                  font: PixelFont.tiny,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: PixelText(
                    formatHms(_totalSeconds),
                    color: p.accent,
                    font: PixelFont.large,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _keypad(p),
        ],
      ),
    );
  }

  Widget _field(int index, String label, PixelPalette p) {
    final selected = _selected == index;
    final value = _valueAt(index);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(index),
        child: Column(
          children: [
            PixelText(
              label,
              color: selected ? p.accent : p.textFaint,
              font: PixelFont.tiny,
            ),
            const SizedBox(height: 6),
            PixelPanel(
              palette: p,
              fill: selected ? p.accent : p.panelAlt,
              border: selected ? p.accent : p.outline,
              shadow: p.shadow,
              shadowOffset: const Offset(1, 1),
              borderCells: 1,
              radiusCells: 1,
              padding: EdgeInsets.zero,
              child: SizedBox(
                height: 62,
                child: Center(
                  child: PixelText(
                    value.toString().padLeft(2, '0'),
                    color: selected ? p.accentInk : p.text,
                    font: PixelFont.large,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _keypad(PixelPalette p) {
    Widget row(List<String> labels, {bool small = false}) {
      return Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            Expanded(
              child: _KeypadKey(
                label: labels[i],
                small: small && labels[i].length > 1,
                palette: p,
                onTap: () {
                  final label = labels[i];
                  if (label == 'CLR') {
                    _clear();
                  } else if (label == 'DEL') {
                    _backspace();
                  } else {
                    _digit(int.parse(label));
                  }
                },
              ),
            ),
            if (i != labels.length - 1) const SizedBox(width: 8),
          ],
        ],
      );
    }

    return Column(
      children: [
        row(const ['1', '2', '3']),
        const SizedBox(height: 8),
        row(const ['4', '5', '6']),
        const SizedBox(height: 8),
        row(const ['7', '8', '9']),
        const SizedBox(height: 8),
        row(const ['CLR', '0', 'DEL'], small: true),
      ],
    );
  }
}

class _KeypadKey extends StatefulWidget {
  const _KeypadKey({
    required this.label,
    required this.small,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool small;
  final PixelPalette palette;
  final VoidCallback onTap;

  @override
  State<_KeypadKey> createState() => _KeypadKeyState();
}

class _KeypadKeyState extends State<_KeypadKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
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
        fill: _pressed ? p.accent : p.panelAlt,
        border: _pressed ? p.accent : p.outline,
        shadow: p.shadow,
        shadowOffset: _pressed ? Offset.zero : const Offset(1, 1),
        borderCells: 1,
        radiusCells: 1,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 48,
          child: Center(
            child: PixelText(
              widget.label,
              color: _pressed
                  ? p.accentInk
                  : (widget.small ? p.textDim : p.text),
              font: widget.small ? PixelFont.tiny : PixelFont.large,
            ),
          ),
        ),
      ),
    );
  }
}
