import '../models/student.dart';
import '../models/group_model.dart';
import '../models/activity_model.dart';
import '../models/custom_column_model.dart';

class CsvImportResult {
  final Map<String, List<String>> groupToUsns; // GroupName -> List of USNs
  final List<String> unknownUsns;
  final List<String> duplicateUsns;
  final int totalRowsParsed;
  final String? errorMessage;

  const CsvImportResult({
    required this.groupToUsns,
    this.unknownUsns = const [],
    this.duplicateUsns = const [],
    this.totalRowsParsed = 0,
    this.errorMessage,
  });

  bool get hasErrors => errorMessage != null || unknownUsns.isNotEmpty;
}

class CsvService {
  /// Encodes a cell according to RFC 4180.
  static String escapeCell(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      final escaped = value.replaceAll('"', '""');
      return '"$escaped"';
    }
    return value;
  }

  /// Parses RFC 4180 compliant CSV string into a 2D list of strings.
  static List<List<String>> parseCsv(String input) {
    final List<List<String>> rows = [];
    List<String> currentRow = [];
    final StringBuffer currentCell = StringBuffer();
    bool insideQuotes = false;
    int i = 0;

    while (i < input.length) {
      final char = input[i];

      if (insideQuotes) {
        if (char == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            currentCell.write('"');
            i++; // skip escaped quote
          } else {
            insideQuotes = false;
          }
        } else {
          currentCell.write(char);
        }
      } else {
        if (char == '"') {
          insideQuotes = true;
        } else if (char == ',') {
          currentRow.add(currentCell.toString().trim());
          currentCell.clear();
        } else if (char == '\n' || char == '\r') {
          currentRow.add(currentCell.toString().trim());
          currentCell.clear();
          if (currentRow.any((c) => c.isNotEmpty)) {
            rows.add(currentRow);
          }
          currentRow = [];
          if (char == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
            i++; // skip \r\n
          }
        } else {
          currentCell.write(char);
        }
      }
      i++;
    }

    if (currentCell.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentCell.toString().trim());
      if (currentRow.any((c) => c.isNotEmpty)) {
        rows.add(currentRow);
      }
    }

    return rows;
  }

  /// Generates a CSV of all groups with project info, members, and custom columns.
  static String exportGroupsCsv({
    required ActivityModel activity,
    required List<GroupModel> groups,
    required List<CustomColumnModel> customColumns,
    required Map<String, String> columnValues,
  }) {
    final buffer = StringBuffer();

    // Headers
    final headers = [
      'Group Number',
      'Group Name',
      'Project Title',
      'Faculty Guide',
      'Status',
      'Progress (%)',
      'Leader USN',
      'Leader Name',
      'Member USNs',
      'Member Names',
      'Notes',
    ];

    for (final col in customColumns.where((c) => c.scope == 'group')) {
      headers.add(col.name);
    }

    buffer.writeln(headers.map(escapeCell).join(','));

    // Rows
    for (final g in groups) {
      final leader = g.leader;
      final leaderUsn = leader?.student?.usn ?? '';
      final leaderName = leader?.student?.name ?? '';
      final memberUsns = g.members.map((m) => m.student?.usn ?? '').join('; ');
      final memberNames = g.members.map((m) => m.student?.name ?? '').join('; ');

      final row = [
        g.groupNumber.toString(),
        g.name,
        g.projectTitle,
        g.facultyGuide,
        g.status,
        g.progressPct.toStringAsFixed(1),
        leaderUsn,
        leaderName,
        memberUsns,
        memberNames,
        g.notes,
      ];

      for (final col in customColumns.where((c) => c.scope == 'group')) {
        final val = columnValues['${col.id}-${g.id}'] ?? '';
        row.add(val);
      }

      buffer.writeln(row.map(escapeCell).join(','));
    }

    return buffer.toString();
  }

  /// Generates a student-centric allocation CSV (Sl, USN, Name, Group, Role).
  static String exportStudentAllocationsCsv({
    required ActivityModel activity,
    required List<Student> allStudents,
    required List<GroupModel> groups,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(['Sl', 'USN', 'Student Name', 'Group Number', 'Group Name', 'Role', 'Project Title', 'Faculty Guide']
        .map(escapeCell)
        .join(','));

    // Map student ID to their assigned group and membership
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

    for (int i = 0; i < allStudents.length; i++) {
      final s = allStudents[i];
      final g = studentGroupMap[s.id];
      final isLeader = studentLeaderMap[s.id] ?? false;

      final row = [
        (i + 1).toString(),
        s.usn,
        s.name,
        g?.groupNumber.toString() ?? 'Unassigned',
        g?.name ?? 'Unassigned',
        g != null ? (isLeader ? 'Leader' : 'Member') : '-',
        g?.projectTitle ?? '',
        g?.facultyGuide ?? '',
      ];

      buffer.writeln(row.map(escapeCell).join(','));
    }

    return buffer.toString();
  }

  /// Downloadable Import Template CSV
  static String generateImportTemplateCsv() {
    final buffer = StringBuffer();
    buffer.writeln(['Group Name', 'USN', 'Is Leader (Yes/No)', 'Project Title', 'Faculty Guide']
        .map(escapeCell)
        .join(','));

    buffer.writeln(['Group 01', '1NH25CS478-T', 'Yes', 'AI Smart Attendance', 'Dr. Smith'].map(escapeCell).join(','));
    buffer.writeln(['Group 01', '1NH25CS673-T', 'No', 'AI Smart Attendance', 'Dr. Smith'].map(escapeCell).join(','));
    buffer.writeln(['Group 01', '1NH25CS600-T', 'No', 'AI Smart Attendance', 'Dr. Smith'].map(escapeCell).join(','));
    buffer.writeln(['Group 02', '1NH25CS075-T', 'Yes', 'IoT Weather Monitoring', 'Prof. Kumar'].map(escapeCell).join(','));

    return buffer.toString();
  }

  /// Parses an imported CSV and matches students against existing database roster by USN.
  static CsvImportResult parseImportCsv({
    required String csvContent,
    required List<Student> existingStudents,
  }) {
    final rows = parseCsv(csvContent);
    if (rows.length < 2) {
      return const CsvImportResult(
        groupToUsns: {},
        errorMessage: 'CSV file is empty or missing headers.',
      );
    }

    // Header matching (case-insensitive)
    final headerRow = rows[0].map((h) => h.toLowerCase()).toList();
    int groupColIdx = headerRow.indexWhere((h) => h.contains('group'));
    int usnColIdx = headerRow.indexWhere((h) => h.contains('usn'));

    if (groupColIdx == -1 || usnColIdx == -1) {
      // Fallback: assume column 0 is Group, column 1 is USN
      groupColIdx = 0;
      usnColIdx = 1;
    }

    final validUsnSet = existingStudents.map((s) => s.usn.toUpperCase()).toSet();
    final Map<String, List<String>> groupToUsns = {};
    final List<String> unknownUsns = [];
    final Set<String> seenUsns = {};
    final List<String> duplicateUsns = [];

    for (int r = 1; r < rows.length; r++) {
      final row = rows[r];
      if (row.length <= groupColIdx || row.length <= usnColIdx) continue;

      final groupName = row[groupColIdx].trim();
      final usn = row[usnColIdx].trim().toUpperCase();

      if (groupName.isEmpty || usn.isEmpty) continue;

      if (!validUsnSet.contains(usn) && !validUsnSet.contains('$usn-T')) {
        unknownUsns.add(usn);
      } else {
        final normalizedUsn = validUsnSet.contains(usn) ? usn : '$usn-T';
        if (seenUsns.contains(normalizedUsn)) {
          duplicateUsns.add(normalizedUsn);
        } else {
          seenUsns.add(normalizedUsn);
          groupToUsns.putIfAbsent(groupName, () => []).add(normalizedUsn);
        }
      }
    }

    return CsvImportResult(
      groupToUsns: groupToUsns,
      unknownUsns: unknownUsns,
      duplicateUsns: duplicateUsns,
      totalRowsParsed: rows.length - 1,
    );
  }
}
