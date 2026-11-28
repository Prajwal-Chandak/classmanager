class ActivityEvaluationCriteria {
  final int id;
  final int activityId;
  final String title;
  final double maxMarks;
  final double weight;
  final String scope; // 'group' or 'student'
  final int displayOrder;

  const ActivityEvaluationCriteria({
    required this.id,
    required this.activityId,
    required this.title,
    this.maxMarks = 10.0,
    this.weight = 1.0,
    this.scope = 'group',
    this.displayOrder = 0,
  });

  static const List<String> defaultCriteria = [
    'Innovation & Originality',
    'Technical Complexity',
    'Implementation & Demo',
    'Documentation & Report',
    'Presentation & Q&A',
    'Teamwork & Collaboration',
  ];

  ActivityEvaluationCriteria copyWith({
    int? id,
    int? activityId,
    String? title,
    double? maxMarks,
    double? weight,
    String? scope,
    int? displayOrder,
  }) {
    return ActivityEvaluationCriteria(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      title: title ?? this.title,
      maxMarks: maxMarks ?? this.maxMarks,
      weight: weight ?? this.weight,
      scope: scope ?? this.scope,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'title': title,
      'max_marks': maxMarks,
      'weight': weight,
      'scope': scope,
      'display_order': displayOrder,
    };
  }

  factory ActivityEvaluationCriteria.fromMap(Map<String, dynamic> map) {
    return ActivityEvaluationCriteria(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      title: map['title'] as String,
      maxMarks: (map['max_marks'] as num?)?.toDouble() ?? 10.0,
      weight: (map['weight'] as num?)?.toDouble() ?? 1.0,
      scope: (map['scope'] as String?) ?? 'group',
      displayOrder: (map['display_order'] as int?) ?? 0,
    );
  }
}

class EvaluationScore {
  final int id;
  final int criteriaId;
  final int groupId;
  final int? studentId;
  final double marksObtained;
  final String remarks;
  final String updatedAt;

  const EvaluationScore({
    required this.id,
    required this.criteriaId,
    required this.groupId,
    this.studentId,
    required this.marksObtained,
    this.remarks = '',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'criteria_id': criteriaId,
      'group_id': groupId,
      'student_id': studentId,
      'marks_obtained': marksObtained,
      'remarks': remarks,
      'updated_at': updatedAt,
    };
  }

  factory EvaluationScore.fromMap(Map<String, dynamic> map) {
    return EvaluationScore(
      id: map['id'] as int,
      criteriaId: map['criteria_id'] as int,
      groupId: map['group_id'] as int,
      studentId: map['student_id'] as int?,
      marksObtained: (map['marks_obtained'] as num?)?.toDouble() ?? 0.0,
      remarks: (map['remarks'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }
}
