import 'package:flutter_test/flutter_test.dart';
import 'package:class_tracker/models/student.dart';
import 'package:class_tracker/models/activity_model.dart';
import 'package:class_tracker/models/group_model.dart';
import 'package:class_tracker/models/group_member.dart';
import 'package:class_tracker/models/custom_column_model.dart';
import 'package:class_tracker/models/milestone_model.dart';
import 'package:class_tracker/models/evaluation_model.dart';
import 'package:class_tracker/services/csv_service.dart';
import 'package:class_tracker/database/initial_seed.dart';

void main() {
  group('Groups & Projects Architecture Tests', () {
    test('Activity templates include all required categories', () {
      expect(ActivityModel.templates.length, equals(12));
      final names = ActivityModel.templates.map((t) => t.name).toList();
      expect(names, contains('Mini Project'));
      expect(names, contains('Major Project'));
      expect(names, contains('Community Project'));
      expect(names, contains('Lab Groups'));
      expect(names, contains('Seminar'));
      expect(names, contains('Presentation'));
      expect(names, contains('Assignment'));
      expect(names, contains('Hackathon'));
      expect(names, contains('Competition'));
      expect(names, contains('Classroom Activity'));
      expect(names, contains('Industrial Visit'));
      expect(names, contains('Custom Activity'));
    });

    test('Group model correctly identifies group leader and members', () {
      const student1 = Student(id: 1, name: 'PRAJWAL CHANDAK', usn: '1NH25CS532-T');
      const student2 = Student(id: 2, name: 'NANDANA D SHENOY', usn: '1NH25CS478-T');

      const member1 = GroupMember(
        id: 1,
        activityId: 1,
        groupId: 1,
        studentId: 1,
        isLeader: true,
        joinedAt: '2026-11-28',
        student: student1,
      );

      const member2 = GroupMember(
        id: 2,
        activityId: 1,
        groupId: 1,
        studentId: 2,
        isLeader: false,
        joinedAt: '2026-11-28',
        student: student2,
      );

      const group = GroupModel(
        id: 1,
        activityId: 1,
        groupNumber: 1,
        name: 'Group 01',
        projectTitle: 'Smart Attendance AI',
        leaderStudentId: 1,
        createdAt: '2026-11-28',
        updatedAt: '2026-11-28',
        members: [member1, member2],
      );

      expect(group.memberCount, equals(2));
      expect(group.leader?.studentId, equals(1));
      expect(group.leader?.student?.name, equals('PRAJWAL CHANDAK'));
    });

    test('CSV RFC-4180 parsing handles quotes, commas, and escapes', () {
      const csvData = '''Group Name,USN,Is Leader (Yes/No),Project Title
"Group 01","1NH25CS478-T",Yes,"AI, ML & Robotics"
"Group 02","1NH25CS673-T",No,"Cloud ""Serverless"" App"''';

      final rows = CsvService.parseCsv(csvData);
      expect(rows.length, equals(3));
      expect(rows[0], equals(['Group Name', 'USN', 'Is Leader (Yes/No)', 'Project Title']));
      expect(rows[1][3], equals('AI, ML & Robotics'));
      expect(rows[2][3], equals('Cloud "Serverless" App'));
    });

    test('CSV Import correctly matches existing 62 students by USN', () {
      final students = InitialSeed.getInitialStudents();
      expect(students.length, equals(62));

      const sampleCsv = '''Group Name,USN
Group 01,1NH25CS478-T
Group 01,1NH25CS673-T
Group 02,1NH25CS600-T
Group 02,INVALID_USN_999''';

      final result = CsvService.parseImportCsv(
        csvContent: sampleCsv,
        existingStudents: students,
      );

      expect(result.groupToUsns.length, equals(2));
      expect(result.groupToUsns['Group 01']?.length, equals(2));
      expect(result.groupToUsns['Group 02']?.length, equals(1));
      expect(result.unknownUsns, contains('INVALID_USN_999'));
    });

    test('Custom column preset names and data types are verified', () {
      expect(CustomColumnModel.presetColumnNames, contains('Project Title'));
      expect(CustomColumnModel.presetColumnNames, contains('GitHub Repository'));
      expect(CustomColumnModel.presetColumnNames, contains('Review 1 Marks'));
      expect(CustomColumnModel.supportedTypes, contains('formula'));
      expect(CustomColumnModel.supportedTypes, contains('rating'));
      expect(CustomColumnModel.supportedTypes, contains('marks'));
    });
  });
}
