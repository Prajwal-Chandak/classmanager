import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/student.dart';
import '../models/class_info.dart';
import '../models/activity_model.dart';
import '../models/group_model.dart';
import '../models/custom_column_model.dart';
import '../models/evaluation_model.dart';

enum GroupsPdfFormat {
  groupList,
  studentAllocation,
  projectTitlesAndGuides,
  evaluationMarks,
  unassignedOnly,
}

class GroupsPdfOptions {
  final GroupsPdfFormat format;
  final bool isLandscape;
  final bool includeUsn;
  final bool includeLeader;
  final bool includeProjectTitle;
  final bool includeFacultyGuide;
  final bool includeStatus;
  final bool includeProgress;
  final bool includeMarks;
  final bool printFriendlyBw;
  final String customTitle;
  final List<int> selectedGroupIds;

  const GroupsPdfOptions({
    this.format = GroupsPdfFormat.groupList,
    this.isLandscape = false,
    this.includeUsn = true,
    this.includeLeader = true,
    this.includeProjectTitle = true,
    this.includeFacultyGuide = true,
    this.includeStatus = true,
    this.includeProgress = true,
    this.includeMarks = true,
    this.printFriendlyBw = false,
    this.customTitle = '',
    this.selectedGroupIds = const [],
  });
}

class GroupsPdfService {
  static Future<Uint8List> generateGroupsPdf({
    required ClassInfo classInfo,
    required ActivityModel activity,
    required List<GroupModel> allGroups,
    required List<Student> allStudents,
    required List<CustomColumnModel> customColumns,
    required Map<String, String> columnValues,
    required List<ActivityEvaluationCriteria> criteria,
    required Map<String, EvaluationScore> scores,
    required GroupsPdfOptions options,
  }) async {
    final pdf = pw.Document();

    final targetGroups = options.selectedGroupIds.isNotEmpty
        ? allGroups.where((g) => options.selectedGroupIds.contains(g.id)).toList()
        : allGroups;

    final formattedDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final title = options.customTitle.isNotEmpty
        ? options.customTitle
        : '${activity.name} – Group Management Report';

    final pageFormat = options.isLandscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;

    final primaryColor = options.printFriendlyBw
        ? PdfColors.grey800
        : PdfColor.fromHex('4F46E5');
    final headerBgColor = options.printFriendlyBw
        ? PdfColors.grey300
        : PdfColor.fromHex('EEF2FF');
    final tableHeaderBg = options.printFriendlyBw
        ? PdfColors.grey700
        : PdfColor.fromHex('4F46E5');
    final tableHeaderTx = PdfColors.white;

    // Assigned and unassigned students
    final assignedStudentIds = <int>{};
    for (final g in allGroups) {
      for (final m in g.members) {
        assignedStudentIds.add(m.studentId);
      }
    }
    final unassignedStudents =
        allStudents.where((s) => !assignedStudentIds.contains(s.id)).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(22),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildInstitutionHeader(classInfo, activity, title, formattedDate, primaryColor, headerBgColor),
              pw.SizedBox(height: 6),
              _buildStatsBar(
                totalStudents: allStudents.length,
                totalGroups: targetGroups.length,
                assignedCount: assignedStudentIds.length,
                unassignedCount: unassignedStudents.length,
                printFriendly: options.printFriendlyBw,
              ),
              pw.SizedBox(height: 10),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Class Tracker • ${classInfo.className} • ${activity.name}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              ),
            ],
          );
        },
        build: (pw.Context context) {
          if (options.format == GroupsPdfFormat.unassignedOnly) {
            return [
              _buildUnassignedTable(unassignedStudents, tableHeaderBg, tableHeaderTx),
            ];
          } else if (options.format == GroupsPdfFormat.studentAllocation) {
            return [
              _buildStudentAllocationTable(allStudents, allGroups, tableHeaderBg, tableHeaderTx, options),
            ];
          } else if (options.format == GroupsPdfFormat.evaluationMarks) {
            return [
              _buildEvaluationMarksTable(targetGroups, criteria, scores, tableHeaderBg, tableHeaderTx, options),
            ];
          } else {
            // Default: Group List with project info & members
            return [
              _buildGroupsTable(targetGroups, tableHeaderBg, tableHeaderTx, options, printFriendly: options.printFriendlyBw),
              if (unassignedStudents.isNotEmpty && options.selectedGroupIds.isEmpty) ...[
                pw.SizedBox(height: 16),
                pw.Text(
                  'Unassigned Students (${unassignedStudents.length})',
                  style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: primaryColor),
                ),
                pw.SizedBox(height: 6),
                _buildUnassignedTable(unassignedStudents, tableHeaderBg, tableHeaderTx),
              ],
            ];
          }
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildInstitutionHeader(
    ClassInfo classInfo,
    ActivityModel activity,
    String title,
    String printDate,
    PdfColor primaryColor,
    PdfColor headerBg,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        color: headerBg,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                classInfo.institution.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              pw.Text('Date: $printDate', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
            ],
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            'Department of ${classInfo.department} • ${classInfo.className} • ${classInfo.block} • ${classInfo.room}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
          ),
          pw.SizedBox(height: 4),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              if (activity.subjectName.isNotEmpty)
                pw.Text(
                  'Subject: ${activity.subjectName} ${activity.subjectCode.isNotEmpty ? "(${activity.subjectCode})" : ""}',
                  style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey800),
                ),
              if (activity.facultyCoordinator.isNotEmpty)
                pw.Text(
                  'Coordinator: ${activity.facultyCoordinator}',
                  style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey800),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildStatsBar({
    required int totalStudents,
    required int totalGroups,
    required int assignedCount,
    required int unassignedCount,
    required bool printFriendly,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: pw.BoxDecoration(
        color: printFriendly ? PdfColors.grey200 : PdfColor.fromHex('F1F5F9'),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Total Students: $totalStudents', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800)),
          pw.Text('Total Groups: $totalGroups', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800)),
          pw.Text('Assigned: $assignedCount', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800)),
          pw.Text(
            'Unassigned: $unassignedCount',
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: unassignedCount > 0 ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: unassignedCount > 0 ? (printFriendly ? PdfColors.black : PdfColors.red800) : PdfColors.grey800,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildGroupsTable(
    List<GroupModel> groups,
    PdfColor headerBg,
    PdfColor headerTx,
    GroupsPdfOptions options, {
    required bool printFriendly,
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: {
        0: const pw.FixedColumnWidth(28), // Grp #
        1: const pw.FlexColumnWidth(1.2), // Grp Name & Title
        2: const pw.FlexColumnWidth(2.2), // Members & USNs
        3: const pw.FlexColumnWidth(1.0), // Guide & Status
        4: const pw.FixedColumnWidth(40), // Progress
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: headerBg),
          children: [
            _cell('Grp #', bold: true, color: headerTx, align: pw.TextAlign.center),
            _cell('Group & Project Title', bold: true, color: headerTx),
            _cell('Team Members (Leader marked with ★)', bold: true, color: headerTx),
            _cell('Faculty Guide & Status', bold: true, color: headerTx),
            _cell('Progress', bold: true, color: headerTx, align: pw.TextAlign.center),
          ],
        ),
        for (int i = 0; i < groups.length; i++) ...[
          () {
            final g = groups[i];
            final membersText = g.members.map((m) {
              final isLeader = m.isLeader || m.studentId == g.leaderStudentId;
              final usnStr = options.includeUsn && m.student != null ? ' (${m.student!.usn})' : '';
              return '${isLeader ? "★ " : "• "}${m.student?.name ?? "Student ${m.studentId}"}$usnStr';
            }).join('\n');

            final titlePart = g.projectTitle.isNotEmpty ? '\n"${g.projectTitle}"' : '';
            final guidePart = g.facultyGuide.isNotEmpty ? 'Guide: ${g.facultyGuide}\n' : '';

            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: i % 2 == 1 ? PdfColors.grey100 : PdfColors.white,
              ),
              children: [
                _cell('${g.groupNumber}', bold: true, align: pw.TextAlign.center),
                _cell('${g.name}$titlePart', bold: true),
                _cell(membersText.isNotEmpty ? membersText : 'No members assigned'),
                _cell('$guidePart${g.status}'),
                _cell('${g.progressPct.toStringAsFixed(0)}%', align: pw.TextAlign.center),
              ],
            );
          }(),
        ],
      ],
    );
  }

  static pw.Widget _buildStudentAllocationTable(
    List<Student> students,
    List<GroupModel> groups,
    PdfColor headerBg,
    PdfColor headerTx,
    GroupsPdfOptions options,
  ) {
    final studentGroupMap = <int, GroupModel>{};
    final studentLeaderMap = <int, bool>{};

    for (final g in groups) {
      for (final m in g.members) {
        studentGroupMap[m.studentId] = g;
        if (m.isLeader || m.studentId == g.leaderStudentId) {
          studentLeaderMap[m.studentId] = true;
        }
      }
    }

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(24),
        1: pw.FixedColumnWidth(80),
        2: pw.FlexColumnWidth(2.0),
        3: pw.FlexColumnWidth(1.2),
        4: pw.FlexColumnWidth(1.5),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: headerBg),
          children: [
            _cell('Sl', bold: true, color: headerTx, align: pw.TextAlign.center),
            _cell('USN', bold: true, color: headerTx),
            _cell('Student Name', bold: true, color: headerTx),
            _cell('Assigned Group', bold: true, color: headerTx),
            _cell('Role / Project Title', bold: true, color: headerTx),
          ],
        ),
        for (int i = 0; i < students.length; i++) ...[
          () {
            final s = students[i];
            final g = studentGroupMap[s.id];
            final isLeader = studentLeaderMap[s.id] ?? false;

            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: g == null
                    ? PdfColor.fromHex('FEE2E2')
                    : (i % 2 == 1 ? PdfColors.grey100 : PdfColors.white),
              ),
              children: [
                _cell('${i + 1}', align: pw.TextAlign.center),
                _cell(s.usn),
                _cell(s.name, bold: true),
                _cell(g != null ? '${g.name} (#${g.groupNumber})' : 'Unassigned',
                    bold: g == null),
                _cell(g != null
                    ? '${isLeader ? "★ Leader" : "Member"}${g.projectTitle.isNotEmpty ? " • ${g.projectTitle}" : ""}'
                    : '-'),
              ],
            );
          }(),
        ],
      ],
    );
  }

  static pw.Widget _buildEvaluationMarksTable(
    List<GroupModel> groups,
    List<ActivityEvaluationCriteria> criteria,
    Map<String, EvaluationScore> scores,
    PdfColor headerBg,
    PdfColor headerTx,
    GroupsPdfOptions options,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: headerBg),
          children: [
            _cell('Grp #', bold: true, color: headerTx, align: pw.TextAlign.center),
            _cell('Group Name & Project', bold: true, color: headerTx),
            for (final c in criteria)
              _cell('${c.title}\n(/${c.maxMarks.toStringAsFixed(0)})',
                  bold: true, color: headerTx, align: pw.TextAlign.center),
            _cell('Total', bold: true, color: headerTx, align: pw.TextAlign.center),
          ],
        ),
        for (int i = 0; i < groups.length; i++) ...[
          () {
            final g = groups[i];
            double totalObtained = 0.0;
            double totalMax = 0.0;

            for (final c in criteria) {
              final sc = scores['${c.id}-${g.id}'];
              totalObtained += sc?.marksObtained ?? 0.0;
              totalMax += c.maxMarks;
            }

            return pw.TableRow(
              decoration: pw.BoxDecoration(
                color: i % 2 == 1 ? PdfColors.grey100 : PdfColors.white,
              ),
              children: [
                _cell('${g.groupNumber}', align: pw.TextAlign.center, bold: true),
                _cell('${g.name}\n${g.projectTitle}'),
                for (final c in criteria) ...[
                  () {
                    final sc = scores['${c.id}-${g.id}'];
                    final val = sc != null ? sc.marksObtained.toStringAsFixed(1) : '-';
                    return _cell(val, align: pw.TextAlign.center);
                  }(),
                ],
                _cell('${totalObtained.toStringAsFixed(1)} / ${totalMax.toStringAsFixed(0)}',
                    bold: true, align: pw.TextAlign.center),
              ],
            );
          }(),
        ],
      ],
    );
  }

  static pw.Widget _buildUnassignedTable(
    List<Student> students,
    PdfColor headerBg,
    PdfColor headerTx,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
      columnWidths: const {
        0: pw.FixedColumnWidth(30),
        1: pw.FixedColumnWidth(100),
        2: pw.FlexColumnWidth(2),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: headerBg),
          children: [
            _cell('Sl', bold: true, color: headerTx, align: pw.TextAlign.center),
            _cell('USN', bold: true, color: headerTx),
            _cell('Student Name', bold: true, color: headerTx),
          ],
        ),
        for (int i = 0; i < students.length; i++) ...[
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: i % 2 == 1 ? PdfColors.grey100 : PdfColors.white,
            ),
            children: [
              _cell('${i + 1}', align: pw.TextAlign.center),
              _cell(students[i].usn),
              _cell(students[i].name, bold: true),
            ],
          ),
        ],
      ],
    );
  }

  static pw.Widget _cell(
    String text, {
    bool bold = false,
    pw.TextAlign align = pw.TextAlign.left,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: 7.5,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color ?? PdfColors.black,
        ),
      ),
    );
  }
}
