import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/student.dart';
import '../models/task_model.dart';
import '../models/task_record.dart';
import '../models/class_info.dart';

class PrintShareService {
  static Future<void> printPdf(Uint8List pdfBytes, String jobName) async {
    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
      name: jobName,
    );
  }

  static Future<void> sharePdf({
    required Uint8List pdfBytes,
    required String fileName,
    required String textSummary,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pdfBytes, flush: true);

      final xfile = XFile(file.path, mimeType: 'application/pdf', name: fileName);
      await Share.shareXFiles(
        [xfile],
        subject: 'Class Tracker - $fileName',
        text: textSummary,
      );
    } catch (e) {
      debugPrint('Error sharing via share_plus: $e');
      // Fallback to Printing.sharePdf
      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
    }
  }

  static Future<String> savePdfToDevice(Uint8List pdfBytes, String fileName) async {
    Directory? dir;
    if (Platform.isAndroid) {
      dir = Directory('/storage/emulated/0/Download');
      if (!await dir.exists()) {
        dir = await getExternalStorageDirectory();
      }
    } else {
      dir = await getApplicationDocumentsDirectory();
    }

    final savePath = '${dir?.path ?? ""}/$fileName';
    final file = File(savePath);
    await file.writeAsBytes(pdfBytes, flush: true);
    return savePath;
  }

  static String generateWhatsAppSummary({
    required ClassInfo classInfo,
    required List<Student> students,
    required List<TaskModel> targetTasks,
    required Map<int, Map<int, TaskRecord>> allRecords,
  }) {
    final buffer = StringBuffer();
    buffer.writeln("*${classInfo.className}*");
    buffer.writeln("${classInfo.institution} - ${classInfo.department}");
    buffer.writeln("${classInfo.block} | ${classInfo.room}\n");

    for (final task in targetTasks) {
      final records = allRecords[task.id] ?? {};
      final counts = <String, int>{};
      for (final opt in task.options) {
        counts[opt] = 0;
      }
      for (final s in students) {
        final st = records[s.id]?.status ?? task.defaultOption;
        counts[st] = (counts[st] ?? 0) + 1;
      }

      final countsSummary =
          counts.entries.map((e) => '${e.key}: ${e.value}').join(' | ');
      buffer.writeln("*${task.name}* (${task.date})");
      buffer.writeln(countsSummary);
      buffer.writeln("Total: ${students.length}");

      // List pending students
      final pendingStudents = students.where((s) {
        final st = records[s.id]?.status ?? task.defaultOption;
        return st != task.options.first;
      }).toList();

      if (pendingStudents.isNotEmpty) {
        buffer.writeln("\nPending Students (${pendingStudents.length}):");
        for (final s in pendingStudents) {
          final rec = records[s.id];
          final st = rec?.status ?? task.defaultOption;
          final cm = rec?.comment ?? '';
          final usnClean = s.usn.replaceAll('-T', '');
          buffer.writeln("• ${s.name} ($usnClean) - $st${cm.isNotEmpty ? ' [$cm]' : ''}");
        }
      }
      buffer.writeln("");
    }

    return buffer.toString().trim();
  }
}
