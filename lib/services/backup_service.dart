import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database/app_database.dart';

/// Copia de seguridad local: exportar e importar toda la informacion a un
/// archivo JSON (sin conexion).
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  Future<File> exportToFile() async {
    final db = await AppDatabase.instance.database;
    final reminders = await db.query('reminders');
    final lists = await db.query('lists');
    final folders = await db.query('folders');
    final tags = await db.query('tags');

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'reminders': reminders,
      'lists': lists,
      'folders': folders,
      'tags': tags,
    };

    final dir = await getApplicationDocumentsDirectory();
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${dir.path}/recordatorios_backup_$stamp.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file;
  }

  Future<void> exportAndShare() async {
    final file = await exportToFile();
    await Share.shareXFiles([XFile(file.path)], text: 'Copia de seguridad de Recordatorios');
  }

  /// Importa una copia de seguridad elegida por el usuario. Devuelve true si
  /// la importacion se completo correctamente.
  Future<bool> importFromPicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return false;
    final raw = await File(result.files.single.path!).readAsString();
    final map = jsonDecode(raw) as Map<String, dynamic>;

    List<Map<String, dynamic>> asList(String key) =>
        ((map[key] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

    await AppDatabase.instance.restoreRaw(
      reminders: asList('reminders'),
      lists: asList('lists'),
      folders: asList('folders'),
      tags: asList('tags'),
    );
    return true;
  }
}
