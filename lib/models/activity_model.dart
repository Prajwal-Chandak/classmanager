import 'dart:convert';

class ActivityTemplate {
  final String name;
  final String category;
  final int defaultPreferredSize;
  final int defaultMaxSize;
  final String iconName;
  final String colorHex;
  final String description;
  final List<String> defaultMilestones;

  const ActivityTemplate({
    required this.name,
    required this.category,
    required this.defaultPreferredSize,
    required this.defaultMaxSize,
    required this.iconName,
    required this.colorHex,
    required this.description,
    this.defaultMilestones = const [],
  });
}

class ActivityModel {
  final int id;
  final String name;
  final String subjectName;
  final String subjectCode;
  final String category;
  final String description;
  final String facultyCoordinator;
  final String createdDate; // YYYY-MM-DD
  final String deadline; // YYYY-MM-DD
  final String semester;
  final String section;
  final int preferredGroupSize;
  final int maxGroupSize;
  final int targetNumGroups;
  final String colorHex;
  final String iconName;
  final bool isArchived;
  final bool isPinned;
  final bool isLocked;
  final bool allowMultipleMemberships;
  final Map<String, dynamic> customFields;
  final String createdAt;
  final String updatedAt;

  const ActivityModel({
    required this.id,
    required this.name,
    this.subjectName = '',
    this.subjectCode = '',
    this.category = 'Mini Project',
    this.description = '',
    this.facultyCoordinator = '',
    required this.createdDate,
    this.deadline = '',
    this.semester = 'III',
    this.section = 'D',
    this.preferredGroupSize = 4,
    this.maxGroupSize = 5,
    this.targetNumGroups = 0,
    this.colorHex = '#4F46E5',
    this.iconName = 'workspaces',
    this.isArchived = false,
    this.isPinned = false,
    this.isLocked = false,
    this.allowMultipleMemberships = false,
    this.customFields = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  static const List<ActivityTemplate> templates = [
    ActivityTemplate(
      name: 'Mini Project',
      category: 'Project',
      defaultPreferredSize: 4,
      defaultMaxSize: 4,
      iconName: 'code',
      colorHex: '#4F46E5', // Indigo
      description: 'Semester mini-project with implementation and demonstration.',
      defaultMilestones: [
        'Problem Statement & Synopsis',
        'Literature Review',
        'System Architecture & Design',
        'Prototype Implementation',
        'Phase 1 Review',
        'Testing & Final Demonstration',
        'Final Project Report',
      ],
    ),
    ActivityTemplate(
      name: 'Major Project',
      category: 'Project',
      defaultPreferredSize: 4,
      defaultMaxSize: 4,
      iconName: 'account_tree',
      colorHex: '#7C3AED', // Violet
      description: 'Comprehensive capstone or final year major project.',
      defaultMilestones: [
        'Domain & Guide Selection',
        'Synopsis Submission',
        'Phase 1 Review (SRS & Design)',
        'Phase 2 Review (Implementation)',
        'Paper Publication / Draft',
        'Final External Review & Viva',
      ],
    ),
    ActivityTemplate(
      name: 'Community Project',
      category: 'Social / Outreach',
      defaultPreferredSize: 5,
      defaultMaxSize: 6,
      iconName: 'volunteer_activism',
      colorHex: '#10B981', // Emerald
      description: 'Community service and social impact initiatives.',
      defaultMilestones: [
        'Problem Identification in Community',
        'Action Plan Submission',
        'Field Execution & Photos',
        'Impact Summary & Report',
      ],
    ),
    ActivityTemplate(
      name: 'Lab Groups',
      category: 'Laboratory',
      defaultPreferredSize: 2,
      defaultMaxSize: 3,
      iconName: 'science',
      colorHex: '#0284C7', // Sky Blue
      description: 'Laboratory experiment partners and batch allocation.',
      defaultMilestones: [
        'Lab Batch Setup',
        'Weekly Experiment Sign-off',
        'Lab Record Submission',
        'Lab Internal Test',
      ],
    ),
    ActivityTemplate(
      name: 'Seminar',
      category: 'Academic',
      defaultPreferredSize: 1,
      defaultMaxSize: 2,
      iconName: 'school',
      colorHex: '#EA580C', // Orange
      description: 'Technical topic presentation and technical paper review.',
      defaultMilestones: [
        'Topic Approval',
        'PPT Submission',
        'Presentation Delivery',
        'Report Submission',
      ],
    ),
    ActivityTemplate(
      name: 'Presentation',
      category: 'Academic',
      defaultPreferredSize: 3,
      defaultMaxSize: 4,
      iconName: 'slideshow',
      colorHex: '#D97706', // Amber
      description: 'Group presentation on coursework topics.',
      defaultMilestones: [
        'Slide Draft Review',
        'Oral Delivery',
        'Q&A Assessment',
      ],
    ),
    ActivityTemplate(
      name: 'Assignment',
      category: 'Coursework',
      defaultPreferredSize: 2,
      defaultMaxSize: 3,
      iconName: 'assignment',
      colorHex: '#2563EB', // Blue
      description: 'Collaborative case studies and homework assignments.',
      defaultMilestones: [
        'Topic Allotment',
        'Draft Submission',
        'Final Document Hand-in',
      ],
    ),
    ActivityTemplate(
      name: 'Hackathon',
      category: 'Competition',
      defaultPreferredSize: 4,
      defaultMaxSize: 5,
      iconName: 'terminal',
      colorHex: '#EC4899', // Pink
      description: '24-hour sprint or coding challenge teams.',
      defaultMilestones: [
        'Idea Pitch',
        'Core Build',
        'Final Demo & Pitch',
      ],
    ),
    ActivityTemplate(
      name: 'Competition',
      category: 'Contest',
      defaultPreferredSize: 3,
      defaultMaxSize: 4,
      iconName: 'emoji_events',
      colorHex: '#EAB308', // Yellow
      description: 'College, state or national level student competitions.',
      defaultMilestones: [
        'Team Registration',
        'Round 1 Submission',
        'Final Presentation',
      ],
    ),
    ActivityTemplate(
      name: 'Classroom Activity',
      category: 'General',
      defaultPreferredSize: 4,
      defaultMaxSize: 5,
      iconName: 'groups',
      colorHex: '#14B8A6', // Teal
      description: 'In-class group discussions, debates and workshops.',
      defaultMilestones: [
        'Prompt Distribution',
        'Group Deliberation',
        'Conclusion Summary',
      ],
    ),
    ActivityTemplate(
      name: 'Industrial Visit',
      category: 'Outreach',
      defaultPreferredSize: 5,
      defaultMaxSize: 10,
      iconName: 'directions_bus',
      colorHex: '#6366F1', // Indigo Light
      description: 'Field trip coordination and study groups.',
      defaultMilestones: [
        'Parent Consent Forms',
        'Visit Attendance',
        'Visit Summary Report',
      ],
    ),
    ActivityTemplate(
      name: 'Custom Activity',
      category: 'General',
      defaultPreferredSize: 4,
      defaultMaxSize: 5,
      iconName: 'tune',
      colorHex: '#64748B', // Slate
      description: 'Custom activity configured according to your requirements.',
      defaultMilestones: [
        'Phase 1',
        'Phase 2',
        'Completion',
      ],
    ),
  ];

  ActivityModel copyWith({
    int? id,
    String? name,
    String? subjectName,
    String? subjectCode,
    String? category,
    String? description,
    String? facultyCoordinator,
    String? createdDate,
    String? deadline,
    String? semester,
    String? section,
    int? preferredGroupSize,
    int? maxGroupSize,
    int? targetNumGroups,
    String? colorHex,
    String? iconName,
    bool? isArchived,
    bool? isPinned,
    bool? isLocked,
    bool? allowMultipleMemberships,
    Map<String, dynamic>? customFields,
    String? createdAt,
    String? updatedAt,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subjectName: subjectName ?? this.subjectName,
      subjectCode: subjectCode ?? this.subjectCode,
      category: category ?? this.category,
      description: description ?? this.description,
      facultyCoordinator: facultyCoordinator ?? this.facultyCoordinator,
      createdDate: createdDate ?? this.createdDate,
      deadline: deadline ?? this.deadline,
      semester: semester ?? this.semester,
      section: section ?? this.section,
      preferredGroupSize: preferredGroupSize ?? this.preferredGroupSize,
      maxGroupSize: maxGroupSize ?? this.maxGroupSize,
      targetNumGroups: targetNumGroups ?? this.targetNumGroups,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
      isArchived: isArchived ?? this.isArchived,
      isPinned: isPinned ?? this.isPinned,
      isLocked: isLocked ?? this.isLocked,
      allowMultipleMemberships:
          allowMultipleMemberships ?? this.allowMultipleMemberships,
      customFields: customFields ?? this.customFields,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'name': name,
      'subject_name': subjectName,
      'subject_code': subjectCode,
      'category': category,
      'description': description,
      'faculty_coordinator': facultyCoordinator,
      'created_date': createdDate,
      'deadline': deadline,
      'semester': semester,
      'section': section,
      'preferred_group_size': preferredGroupSize,
      'max_group_size': maxGroupSize,
      'target_num_groups': targetNumGroups,
      'color_hex': colorHex,
      'icon_name': iconName,
      'is_archived': isArchived ? 1 : 0,
      'is_pinned': isPinned ? 1 : 0,
      'is_locked': isLocked ? 1 : 0,
      'allow_multiple_memberships': allowMultipleMemberships ? 1 : 0,
      'custom_fields_json': jsonEncode(customFields),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory ActivityModel.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic> fields = {};
    if (map['custom_fields_json'] != null && map['custom_fields_json'] is String) {
      try {
        fields = jsonDecode(map['custom_fields_json'] as String);
      } catch (_) {}
    }

    return ActivityModel(
      id: map['id'] as int,
      name: map['name'] as String,
      subjectName: (map['subject_name'] as String?) ?? '',
      subjectCode: (map['subject_code'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Mini Project',
      description: (map['description'] as String?) ?? '',
      facultyCoordinator: (map['faculty_coordinator'] as String?) ?? '',
      createdDate: (map['created_date'] as String?) ?? '',
      deadline: (map['deadline'] as String?) ?? '',
      semester: (map['semester'] as String?) ?? 'III',
      section: (map['section'] as String?) ?? 'D',
      preferredGroupSize: (map['preferred_group_size'] as int?) ?? 4,
      maxGroupSize: (map['max_group_size'] as int?) ?? 5,
      targetNumGroups: (map['target_num_groups'] as int?) ?? 0,
      colorHex: (map['color_hex'] as String?) ?? '#4F46E5',
      iconName: (map['icon_name'] as String?) ?? 'workspaces',
      isArchived: (map['is_archived'] as int?) == 1,
      isPinned: (map['is_pinned'] as int?) == 1,
      isLocked: (map['is_locked'] as int?) == 1,
      allowMultipleMemberships:
          (map['allow_multiple_memberships'] as int?) == 1,
      customFields: fields,
      createdAt: (map['created_at'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => toMap();
  factory ActivityModel.fromJson(Map<String, dynamic> json) =>
      ActivityModel.fromMap(json);
}
