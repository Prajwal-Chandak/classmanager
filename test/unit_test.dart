import 'package:flutter_test/flutter_test.dart';
import 'package:class_tracker/models/student.dart';
import 'package:class_tracker/models/task_model.dart';
import 'package:class_tracker/models/class_info.dart';
import 'package:class_tracker/models/task_record.dart';
import 'package:class_tracker/database/initial_seed.dart';
import 'package:class_tracker/services/print_share_service.dart';

void main() {
  group('Class Tracker Integrity Tests', () {
    test('Verifies all 62 initial students match exact source', () {
      final students = InitialSeed.getInitialStudents();
      expect(students.length, equals(62));

      // Test first student
      expect(students.first.id, equals(1));
      expect(students.first.name, equals('NANDANA D SHENOY'));
      expect(students.first.usn, equals('1NH25CS478-T'));

      // Test Prajwal Chandak (index 30 -> id 31)
      final prajwal = students.firstWhere((s) => s.name == 'PRAJWAL CHANDAK');
      expect(prajwal.usn, equals('1NH25CS532-T'));

      // Test last student
      expect(students.last.id, equals(62));
      expect(students.last.name, equals('SAANVI SINGH'));
      expect(students.last.usn, equals('1NH25CS005-T'));
    });

    test('Initial attendance task is properly configured', () {
      final task = InitialSeed.getInitialTask();
      expect(task.id, equals(1));
      expect(task.name, equals('Attendance'));
      expect(task.type, equals('check'));
      expect(task.options, equals(['Present', 'Absent']));
      expect(task.defaultIndex, equals(0));
      expect(task.defaultOption, equals('Present'));
    });

    test('Task presets include all 5 required templates', () {
      expect(TaskModel.presets.length, equals(5));
      expect(TaskModel.presets.map((p) => p.name).toList(), [
        'Attendance',
        'Assignment',
        'Fees',
        'Submission',
        'Form / Permission',
      ]);
    });

    test('Quick comments include all 6 original suggestions', () {
      expect(TaskModel.quickComments, equals([
        'On duty',
        'Sick leave',
        'Late',
        'Permission',
        'Medical',
        'Will submit later',
      ]));
    });

    test('Class identity defaults are accurately configured', () {
      const info = ClassInfo();
      expect(info.institution, equals('New Horizon College of Engineering'));
      expect(info.department, equals('Computer Science and Engineering'));
      expect(info.className, equals("III Sem 'D' Sec"));
      expect(info.block, equals('Block NSCB'));
      expect(info.room, equals('Room A101'));
    });

    test('WhatsApp summary generation formats correctly', () {
      final students = InitialSeed.getInitialStudents().take(3).toList();
      final task = InitialSeed.getInitialTask();
      const info = ClassInfo();

      final allRecords = <int, Map<int, TaskRecord>>{
        1: {
          1: const TaskRecord(taskId: 1, studentId: 1, status: 'Present'),
          2: const TaskRecord(
              taskId: 1, studentId: 2, status: 'Absent', comment: 'Medical'),
          3: const TaskRecord(taskId: 1, studentId: 3, status: 'Present'),
        }
      };

      final summary = PrintShareService.generateWhatsAppSummary(
        classInfo: info,
        students: students,
        targetTasks: [task],
        allRecords: allRecords,
      );

      expect(summary.contains("III Sem 'D' Sec"), isTrue);
      expect(summary.contains("New Horizon College of Engineering"), isTrue);
      expect(summary.contains("Present: 2 | Absent: 1"), isTrue);
      expect(summary.contains("NARENDER SUTHAR S J"), isTrue);
      expect(summary.contains("[Medical]"), isTrue);
    });
  });
}
