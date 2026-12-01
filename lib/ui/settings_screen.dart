import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/backup_service.dart';
import '../state/app_store.dart';
import '../state/models.dart';
import 'dialogs.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  Future<void> _backup(PixelPalette p) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await BackupService.save(widget.store.createBackup());
      if (!mounted) return;
      if (result.saved) {
        showPixelToast(context, 'BACKUP SAVED', palette: p);
      }
    } catch (_) {
      if (mounted) {
        showPixelToast(context, 'BACKUP FAILED', palette: p, error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore(PixelPalette p) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await BackupService.pick();
      if (!mounted || result.canceled) return;
      final payload = result.payload;
      if (payload == null) {
        showPixelToast(context, 'INVALID BACKUP FILE', palette: p, error: true);
        return;
      }
      final confirmed = await showPixelConfirm(
        context,
        title: 'RESTORE',
        message:
            'REPLACE ALL CURRENT SETTINGS AND HISTORY WITH THIS BACKUP?',
        confirmLabel: 'RESTORE',
      );
      if (!confirmed || !mounted) return;
      widget.store.restore(payload);
      showPixelToast(context, 'BACKUP RESTORED', palette: p);
    } catch (_) {
      if (mounted) {
        showPixelToast(context, 'RESTORE FAILED', palette: p, error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAll(PixelPalette p) async {
    if (_busy) return;
    final confirmed = await showPixelConfirm(
      context,
      title: 'DELETE DATA',
      message:
          'ERASE ALL SETTINGS, HISTORY AND THE CURRENT TIMER? THIS CANNOT BE UNDONE.',
      confirmLabel: 'DELETE',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    widget.store.deleteAllData();
    showPixelToast(context, 'ALL DATA DELETED', palette: p);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final settings = widget.store.settings;
        return SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, bottomInset + 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PixelSectionTitle(title: 'SETTINGS', palette: p),
                const SizedBox(height: 16),
                PixelPanel(
                  palette: p,
                  fill: p.panel,
                  border: p.outline,
                  shadow: p.shadow,
                  shadowOffset: const Offset(2, 2),
                  radiusCells: 2,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PixelText(
                        'APPEARANCE',
                        color: p.text,
                        font: PixelFont.large,
                        shadowColor: p.outlineDim,
                      ),
                      const SizedBox(height: 16),
                      PixelText(
                        'THEME',
                        color: p.textDim,
                        font: PixelFont.tiny,
                      ),
                      const SizedBox(height: 8),
                      PixelSegmented<AppThemeMode>(
                        values: AppThemeMode.values,
                        labels: const ['DARK', 'LIGHT', 'SYSTEM'],
                        selected: settings.themeMode,
                        palette: p,
                        height: 56,
                        onChanged: (value) {
                          widget.store.updateSettings(
                            settings.copyWith(themeMode: value),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      PixelDivider(color: p.outlineDim, gap: 1),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PixelText(
                                  'OLED DARK',
                                  color: p.text,
                                  font: PixelFont.tiny,
                                ),
                                const SizedBox(height: 5),
                                PixelText(
                                  'PURE BLACK',
                                  color: p.textFaint,
                                  font: PixelFont.tiny,
                                ),
                              ],
                            ),
                          ),
                          PixelSwitch(
                            value: settings.oledDark,
                            palette: p,
                            onChanged: (value) {
                              widget.store.updateSettings(
                                settings.copyWith(oledDark: value),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      PixelDivider(color: p.outlineDim, gap: 1),
                      const SizedBox(height: 14),
                      PixelText(
                        'PALETTE',
                        color: p.textDim,
                        font: PixelFont.tiny,
                      ),
                      const SizedBox(height: 8),
                      _PaletteOption(
                        palette: p,
                        title: 'MONOCHROME',
                        swatches: const [
                          Color(0xFFFFFFFF),
                          Color(0xFF8A8A8A),
                          Color(0xFF000000),
                        ],
                        selected: settings.palette == PaletteStyle.monochrome,
                        onTap: () {
                          widget.store.updateSettings(
                            settings.copyWith(
                              palette: PaletteStyle.monochrome,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      _PaletteOption(
                        palette: p,
                        title: 'NOTHING OS',
                        swatches: const [
                          Color(0xFFE00000),
                          Color(0xFF000000),
                          Color(0xFFFFD400),
                        ],
                        selected: settings.palette == PaletteStyle.nothing,
                        onTap: () {
                          widget.store.updateSettings(
                            settings.copyWith(palette: PaletteStyle.nothing),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PixelPanel(
                  palette: p,
                  fill: p.panel,
                  border: p.outline,
                  shadow: p.shadow,
                  shadowOffset: const Offset(2, 2),
                  radiusCells: 2,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PixelText(
                        'DATA',
                        color: p.text,
                        font: PixelFont.large,
                        shadowColor: p.outlineDim,
                      ),
                      const SizedBox(height: 16),
                      PixelButton(
                        label: 'BACKUP',
                        icon: PixelIcons.download,
                        onPressed: _busy ? null : () => _backup(p),
                        palette: p,
                        height: 52,
                        expand: true,
                      ),
                      const SizedBox(height: 10),
                      PixelButton(
                        label: 'RESTORE',
                        icon: PixelIcons.upload,
                        onPressed: _busy ? null : () => _restore(p),
                        palette: p,
                        height: 52,
                        expand: true,
                      ),
                      const SizedBox(height: 10),
                      PixelButton(
                        label: 'DELETE ALL',
                        icon: PixelIcons.trash,
                        onPressed: _busy ? null : () => _deleteAll(p),
                        palette: p,
                        height: 52,
                        expand: true,
                        danger: true,
                      ),
                      if (_busy) ...[
                        const SizedBox(height: 10),
                        PixelText(
                          'WORKING...',
                          color: p.textFaint,
                          font: PixelFont.tiny,
                          align: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PaletteOption extends StatelessWidget {
  const _PaletteOption({
    required this.palette,
    required this.title,
    required this.swatches,
    required this.selected,
    required this.onTap,
  });

  final PixelPalette palette;
  final String title;
  final List<Color> swatches;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: PixelPanel(
        palette: palette,
        fill: selected ? palette.panelAlt : palette.panel,
        border: selected ? palette.accent : palette.outlineDim,
        shadow: selected ? palette.shadow : null,
        shadowOffset: const Offset(1, 1),
        borderCells: 1,
        radiusCells: 1,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 2 * kCell,
              height: 2 * kCell,
              color: selected ? palette.accent : palette.outlineDim,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PixelText(
                title,
                color: selected ? palette.text : palette.textDim,
                font: PixelFont.tiny,
              ),
            ),
            for (var i = 0; i < swatches.length; i++) ...[
              if (i > 0) const SizedBox(width: kCell),
              Container(
                width: 5 * kCell,
                height: 5 * kCell,
                color: palette.outlineDim,
                padding: const EdgeInsets.all(kCell),
                child: Container(color: swatches[i]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
