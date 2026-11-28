import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../database/app_database.dart';
import '../models/student.dart';

class BackupRestoreService {
  static Future<String?> exportBackup() async {
    try {
      final data = await AppDatabase.instance.exportDatabaseAsJson();
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      final dateStr = DateTime.now().toIso8601String().replaceAll(':', '-');
      final fileName = 'class_tracker_backup_$dateStr.json';

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsString(jsonString);

      // Trigger share sheet so user can save to Drive, WhatsApp, Files, etc.
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json', name: fileName)],
        subject: 'Class Tracker Database Backup',
        text: 'Backup created on ${DateTime.now().toLocal()}',
      );

      return file.path;
    } catch (e) {
      debugPrint('Export backup error: $e');
      rethrow;
    }
  }

  static Future<bool> restoreBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return false;
      }

      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content);

      if (data is Map<String, dynamic> && data.containsKey('students')) {
        await AppDatabase.instance.importDatabaseFromJson(data);
        return true;
      } else {
        throw const FormatException('Invalid backup file format');
      }
    } catch (e) {
      debugPrint('Restore backup error: $e');
      rethrow;
    }
  }

  static Future<void> exportStudentsCsv(List<Student> students) async {
    final buffer = StringBuffer();
    buffer.writeln("Sl,USN,Name");
    for (int i = 0; i < students.length; i++) {
      buffer.writeln('${i + 1},"${students[i].usn}","${students[i].name}"');
    }

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/students_roster.csv');
    await file.writeAsString(buffer.toString());

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv', name: 'students_roster.csv')],
      subject: 'Class Tracker Student Roster',
    );
  }
}
