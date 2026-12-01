import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../state/models.dart';

class BackupSaveResult {
  const BackupSaveResult({required this.saved, this.uri});
  final bool saved;
  final Uri? uri;
}

class BackupPickResult {
  const BackupPickResult({required this.canceled, this.payload});
  final bool canceled;
  final BackupPayload? payload;
}

class BackupService {
  static String fileNameFor(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return 'miniglass-backup-$y-$m-$d-$hh$mm.json';
  }

  static Future<BackupSaveResult> save(BackupPayload payload) async {
    final source = const JsonEncoder.withIndent('  ').convert(payload.toJson());
    final uri = await FilePicker.saveFile(
      dialogTitle: 'SAVE MINIGLASS BACKUP',
      fileName: fileNameFor(DateTime.now()),
      bytes: Uint8List.fromList(utf8.encode(source)),
      mimeType: 'application/json',
    );
    return BackupSaveResult(saved: uri != null, uri: uri);
  }

  static Future<BackupPickResult> pick() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'RESTORE MINIGLASS BACKUP',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (files.isEmpty) {
      return const BackupPickResult(canceled: true);
    }
    try {
      final bytes = await files.first.readAsBytes();
      final payload = BackupPayload.tryParse(utf8.decode(bytes));
      return BackupPickResult(canceled: false, payload: payload);
    } catch (_) {
      return const BackupPickResult(canceled: false);
    }
  }
}
