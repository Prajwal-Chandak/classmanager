import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/student.dart';
import '../models/task_model.dart';
import '../models/task_record.dart';
import '../models/class_info.dart';

class PdfExportOptions {
  final bool allTasks;
  final bool pendingOnly;
  final bool singlePageTwoHalves;

  const PdfExportOptions({
    this.allTasks = false,
    this.pendingOnly = false,
    this.singlePageTwoHalves = true,
  });
}

class PdfService {
  static Future<Uint8List> generateReportPdf({
    required ClassInfo classInfo,
    required List<Student> students,
    required List<TaskModel> tasks,
    required TaskModel currentTask,
    required Map<int, Map<int, TaskRecord>> allRecords,
    required PdfExportOptions options,
  }) async {
    final pdf = pw.Document();

    final targetTasks = options.allTasks ? tasks : [currentTask];

    // Filter students if pending only
    final List<Student> filteredStudents = students.where((s) {
      if (!options.pendingOnly) return true;
      // Pending means status is not the first option (opts[0])
      return targetTasks.any((t) {
        final rec = allRecords[t.id]?[s.id];
        final status = rec?.status ?? t.defaultOption;
        return status != t.options.first;
      });
    }).toList();

    // Calculate Summary string
    final buffer = StringBuffer();
    buffer.write('Total Students: ${students.length}   |   ');
    for (int i = 0; i < targetTasks.length; i++) {
      final t = targetTasks[i];
      final counts = <String, int>{};
      for (final opt in t.options) {
        counts[opt] = 0;
      }
      for (final s in students) {
        final rec = allRecords[t.id]?[s.id];
        final status = rec?.status ?? t.defaultOption;
        counts[status] = (counts[status] ?? 0) + 1;
      }
      final countsStr = counts.entries.map((e) => '${e.key}: ${e.value}').join(' · ');
      buffer.write('${options.allTasks ? "${t.name}: " : ""}$countsStr');
      if (i < targetTasks.length - 1) buffer.write('   |   ');
    }
    if (options.pendingOnly) {
      buffer.write('   (Pending List Only)');
    }
    final summaryText = buffer.toString();

    final formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());

    if (!options.allTasks && options.singlePageTwoHalves) {
      // 1 Page Two-Halves Layout (Compact A4 Portrait)
      final half = (filteredStudents.length / 2).ceil();
      final leftList = filteredStudents.take(half).toList();
      final rightList = filteredStudents.skip(half).toList();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(20),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(classInfo, currentTask.name, currentTask.date, formattedDate),
                pw.SizedBox(height: 4),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('F1F5F9'),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    summaryText,
                    style: pw.TextStyle(
                      fontSize: 7.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('334155'),
                    ),
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Expanded(
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: _buildCompactTable(
                          students: leftList,
                          startIndex: 1,
                          task: currentTask,
                          records: allRecords[currentTask.id] ?? {},
                        ),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Expanded(
                        child: _buildCompactTable(
                          students: rightList,
                          startIndex: half + 1,
                          task: currentTask,
                          records: allRecords[currentTask.id] ?? {},
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 4),
                _buildFooter(),
              ],
            );
          },
        ),
      );
    } else {
      // Standard multi-page / All-Tasks Table Layout
      final isLandscape = options.allTasks && targetTasks.length > 2;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: isLandscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          header: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(
                  classInfo,
                  options.allTasks ? 'All Tasks Report' : currentTask.name,
                  options.allTasks ? '' : currentTask.date,
                  formattedDate,
                ),
                pw.SizedBox(height: 4),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('F1F5F9'),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    summaryText,
                    style: pw.TextStyle(
                      fontSize: 8,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('334155'),
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
              ],
            );
          },
          footer: (pw.Context context) {
            return _buildFooter(pageNumber: context.pageNumber, totalPages: context.pagesCount);
          },
          build: (pw.Context context) {
            return [
              _buildStandardTable(
                students: filteredStudents,
                tasks: targetTasks,
                allRecords: allRecords,
              ),
            ];
          },
        ),
      );
    }

    return pdf.save();
  }

  static pw.Widget _buildHeader(ClassInfo info, String title, String taskDate, String printDate) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  info.institution.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('1E1B4B'),
                  ),
                ),
                pw.Text(
                  'Department of ${info.department}',
                  style: pw.TextStyle(fontSize: 9.5, color: PdfColor.fromHex('475569')),
                ),
              ],
            ),
            pw.Text(
              'Date: $printDate',
              style: pw.TextStyle(fontSize: 8.5, color: PdfColor.fromHex('64748B')),
            ),
          ],
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          "${info.className}  |  ${info.block}  |  ${info.room}  |  $title ${taskDate.isNotEmpty ? '($taskDate)' : ''}",
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('4F46E5'),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildFooter({int? pageNumber, int? totalPages}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          'Generated by Class Tracker Android Application',
          style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('94A3B8')),
        ),
        if (pageNumber != null && totalPages != null)
          pw.Text(
            'Page $pageNumber of $totalPages',
            style: pw.TextStyle(fontSize: 7.5, color: PdfColor.fromHex('94A3B8')),
          ),
      ],
    );
  }

  static pw.Widget _buildCompactTable({
    required List<Student> students,
    required int startIndex,
    required TaskModel task,
    required Map<int, TaskRecord> records,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColor.fromHex('CBD5E1'), width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(22),
        1: pw.FixedColumnWidth(70),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(1.6),
      },
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromHex('4F46E5')),
          children: [
            _tableHeaderCell('#'),
            _tableHeaderCell('USN'),
            _tableHeaderCell('NAME'),
            _tableHeaderCell('STATUS / REMARK'),
          ],
        ),
        // Rows
        for (int i = 0; i < students.length; i++) ...[
          () {
            final s = students[i];
            final rec = records[s.id];
            final status = rec?.status ?? task.defaultOption;
            final comment = rec?.comment ?? '';
            final isPending = status != task.options.first;

            final statusRemark = comment.isNotEmpty ? '$status ($comment)' : status;

            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: isPending ? PdfColor.fromHex('FEE2E2') : (i % 2 == 1 ? PdfColor.fromHex('F8FAFC') : PdfColors.white),
              ),
              children: [
                _tableDataCell('${startIndex + i}', align: pw.TextAlign.center),
                _tableDataCell(s.usn),
                _tableDataCell(s.name, bold: true),
                _tableDataCell(
                  statusRemark,
                  color: isPending ? PdfColor.fromHex('DC2626') : PdfColor.fromHex('16A34A'),
                  bold: true,
                ),
              ],
            );
          }(),
        ],
      ],
    );
  }

  static pw.Widget _buildStandardTable({
    required List<Student> students,
    required List<TaskModel> tasks,
    required Map<int, Map<int, TaskRecord>> allRecords,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColor.fromHex('CBD5E1'), width: 0.5),
      children: [
        // Header
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColor.fromHex('4F46E5')),
          children: [
            _tableHeaderCell('#'),
            _tableHeaderCell('USN'),
            _tableHeaderCell('STUDENT NAME'),
            for (final t in tasks) _tableHeaderCell(t.name),
            if (tasks.length == 1) _tableHeaderCell('REMARKS'),
          ],
        ),
        // Rows
        for (int i = 0; i < students.length; i++) ...[
          () {
            final s = students[i];
            bool anyPending = false;
            for (final t in tasks) {
              final status = allRecords[t.id]?[s.id]?.status ?? t.defaultOption;
              if (status != t.options.first) anyPending = true;
            }

            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: anyPending ? PdfColor.fromHex('FEE2E2') : (i % 2 == 1 ? PdfColor.fromHex('F8FAFC') : PdfColors.white),
              ),
              children: [
                _tableDataCell('${i + 1}', align: pw.TextAlign.center),
                _tableDataCell(s.usn),
                _tableDataCell(s.name, bold: true),
                for (final t in tasks) ...[
                  () {
                    final rec = allRecords[t.id]?[s.id];
                    final status = rec?.status ?? t.defaultOption;
                    final comment = rec?.comment ?? '';
                    final text = (tasks.length > 1 && comment.isNotEmpty)
                        ? '$status\n($comment)'
                        : status;
                    final isPending = status != t.options.first;
                    return _tableDataCell(
                      text,
                      color: isPending ? PdfColor.fromHex('DC2626') : PdfColor.fromHex('16A34A'),
                      bold: true,
                    );
                  }(),
                ],
                if (tasks.length == 1)
                  _tableDataCell(
                    allRecords[tasks.first.id]?[s.id]?.comment ?? '',
                    color: PdfColor.fromHex('4F46E5'),
                  ),
              ],
            );
          }(),
        ],
      ],
    );
  }

  static pw.Widget _tableHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 7.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    );
  }

  static pw.Widget _tableDataCell(
    String text, {
    pw.TextAlign align = pw.TextAlign.left,
    PdfColor? color,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2.5),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 7,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color ?? PdfColor.fromHex('0F172A'),
        ),
      ),
    );
  }
}
