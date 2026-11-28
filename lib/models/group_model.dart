import 'dart:convert';
import 'group_member.dart';

class GroupModel {
  final int id;
  final int activityId;
  final int groupNumber;
  final String name;
  final String projectTitle;
  final String problemStatement;
  final String facultyGuide;
  final String status;
  final int? leaderStudentId;
  final double progressPct;
  final bool isManualProgress;
  final String notes;
  final List<Map<String, String>> links;
  final List<Map<String, String>> attachments;
  final String createdAt;
  final String updatedAt;

  // Loaded member list
  final List<GroupMember> members;

  const GroupModel({
    required this.id,
    required this.activityId,
    required this.groupNumber,
    required this.name,
    this.projectTitle = '',
    this.problemStatement = '',
    this.facultyGuide = '',
    this.status = 'Not started',
    this.leaderStudentId,
    this.progressPct = 0.0,
    this.isManualProgress = false,
    this.notes = '',
    this.links = const [],
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
    this.members = const [],
  });

  static const List<String> statuses = [
    'Not started',
    'Planning',
    'In progress',
    'Under review',
    'Completed',
    'Submitted',
  ];

  GroupMember? get leader {
    try {
      return members.firstWhere((m) => m.isLeader || m.studentId == leaderStudentId);
    } catch (_) {
      return members.isNotEmpty ? members.first : null;
    }
  }

  int get memberCount => members.length;

  GroupModel copyWith({
    int? id,
    int? activityId,
    int? groupNumber,
    String? name,
    String? projectTitle,
    String? problemStatement,
    String? facultyGuide,
    String? status,
    int? leaderStudentId,
    double? progressPct,
    bool? isManualProgress,
    String? notes,
    List<Map<String, String>>? links,
    List<Map<String, String>>? attachments,
    String? createdAt,
    String? updatedAt,
    List<GroupMember>? members,
  }) {
    return GroupModel(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      groupNumber: groupNumber ?? this.groupNumber,
      name: name ?? this.name,
      projectTitle: projectTitle ?? this.projectTitle,
      problemStatement: problemStatement ?? this.problemStatement,
      facultyGuide: facultyGuide ?? this.facultyGuide,
      status: status ?? this.status,
      leaderStudentId: leaderStudentId ?? this.leaderStudentId,
      progressPct: progressPct ?? this.progressPct,
      isManualProgress: isManualProgress ?? this.isManualProgress,
      notes: notes ?? this.notes,
      links: links ?? this.links,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      members: members ?? this.members,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'group_number': groupNumber,
      'name': name,
      'project_title': projectTitle,
      'problem_statement': problemStatement,
      'faculty_guide': facultyGuide,
      'status': status,
      'leader_student_id': leaderStudentId,
      'progress_pct': progressPct,
      'is_manual_progress': isManualProgress ? 1 : 0,
      'notes': notes,
      'links_json': jsonEncode(links),
      'attachments_json': jsonEncode(attachments),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map, {List<GroupMember> members = const []}) {
    List<Map<String, String>> parsedLinks = [];
    if (map['links_json'] is String) {
      try {
        final decoded = jsonDecode(map['links_json'] as String);
        if (decoded is List) {
          parsedLinks = decoded
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
      } catch (_) {}
    }

    List<Map<String, String>> parsedAttachments = [];
    if (map['attachments_json'] is String) {
      try {
        final decoded = jsonDecode(map['attachments_json'] as String);
        if (decoded is List) {
          parsedAttachments = decoded
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        }
      } catch (_) {}
    }

    return GroupModel(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      groupNumber: (map['group_number'] as int?) ?? 1,
      name: map['name'] as String,
      projectTitle: (map['project_title'] as String?) ?? '',
      problemStatement: (map['problem_statement'] as String?) ?? '',
      facultyGuide: (map['faculty_guide'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'Not started',
      leaderStudentId: map['leader_student_id'] as int?,
      progressPct: (map['progress_pct'] as num?)?.toDouble() ?? 0.0,
      isManualProgress: (map['is_manual_progress'] as int?) == 1,
      notes: (map['notes'] as String?) ?? '',
      links: parsedLinks,
      attachments: parsedAttachments,
      createdAt: (map['created_at'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
      members: members,
    );
  }
}
