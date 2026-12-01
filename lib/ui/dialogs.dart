import 'package:flutter/material.dart';

import '../app/theme.dart';
import 'pixel_kit.dart';
import 'pixel_text.dart';

Future<bool> showPixelConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final palette = context.palette;
  final result = await showPixelDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return PixelDialogFrame(
        title: title,
        palette: palette,
        onClose: () => Navigator.of(dialogContext).pop(false),
        actions: Row(
          children: [
            Expanded(
              child: PixelButton(
                label: 'CANCEL',
                onPressed: () => Navigator.of(dialogContext).pop(false),
                palette: palette,
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PixelButton(
                label: confirmLabel,
                onPressed: () => Navigator.of(dialogContext).pop(true),
                palette: palette,
                height: 48,
                fill: danger ? palette.danger : palette.accent,
                foreground: palette.accentInk,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: PixelText(
            message,
            color: palette.textDim,
            font: PixelFont.tiny,
            lineSpacing: 4,
          ),
        ),
      );
    },
  );
  return result ?? false;
}
