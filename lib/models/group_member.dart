import 'student.dart';

class GroupMember {
  final int id;
  final int activityId;
  final int groupId;
  final int studentId;
  final bool isLeader;
  final String joinedAt;

  // Joined student details (populated for convenience in UI)
  final Student? student;

  const GroupMember({
    required this.id,
    required this.activityId,
    required this.groupId,
    required this.studentId,
    this.isLeader = false,
    required this.joinedAt,
    this.student,
  });

  GroupMember copyWith({
    int? id,
    int? activityId,
    int? groupId,
    int? studentId,
    bool? isLeader,
    String? joinedAt,
    Student? student,
  }) {
    return GroupMember(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      groupId: groupId ?? this.groupId,
      studentId: studentId ?? this.studentId,
      isLeader: isLeader ?? this.isLeader,
      joinedAt: joinedAt ?? this.joinedAt,
      student: student ?? this.student,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'group_id': groupId,
      'student_id': studentId,
      'is_leader': isLeader ? 1 : 0,
      'joined_at': joinedAt,
    };
  }

  factory GroupMember.fromMap(Map<String, dynamic> map, {Student? student}) {
    return GroupMember(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      groupId: map['group_id'] as int,
      studentId: map['student_id'] as int,
      isLeader: (map['is_leader'] as int?) == 1,
      joinedAt: (map['joined_at'] as String?) ?? '',
      student: student ??
          (map.containsKey('student_name') && map.containsKey('student_usn')
              ? Student(
                  id: map['student_id'] as int,
                  name: map['student_name'] as String,
                  usn: map['student_usn'] as String,
                )
              : null),
    );
  }
}
