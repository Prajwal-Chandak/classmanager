class ActivityMilestone {
  final int id;
  final int activityId;
  final String title;
  final String description;
  final String targetDate;
  final int displayOrder;
  final double weight;

  const ActivityMilestone({
    required this.id,
    required this.activityId,
    required this.title,
    this.description = '',
    this.targetDate = '',
    this.displayOrder = 0,
    this.weight = 1.0,
  });

  ActivityMilestone copyWith({
    int? id,
    int? activityId,
    String? title,
    String? description,
    String? targetDate,
    int? displayOrder,
    double? weight,
  }) {
    return ActivityMilestone(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      displayOrder: displayOrder ?? this.displayOrder,
      weight: weight ?? this.weight,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'title': title,
      'description': description,
      'target_date': targetDate,
      'display_order': displayOrder,
      'weight': weight,
    };
  }

  factory ActivityMilestone.fromMap(Map<String, dynamic> map) {
    return ActivityMilestone(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      targetDate: (map['target_date'] as String?) ?? '',
      displayOrder: (map['display_order'] as int?) ?? 0,
      weight: (map['weight'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class GroupMilestoneStatus {
  final int id;
  final int groupId;
  final int milestoneId;
  final bool isCompleted;
  final String completionDate;
  final String remarks;

  const GroupMilestoneStatus({
    required this.id,
    required this.groupId,
    required this.milestoneId,
    this.isCompleted = false,
    this.completionDate = '',
    this.remarks = '',
  });

  GroupMilestoneStatus copyWith({
    int? id,
    int? groupId,
    int? milestoneId,
    bool? isCompleted,
    String? completionDate,
    String? remarks,
  }) {
    return GroupMilestoneStatus(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      milestoneId: milestoneId ?? this.milestoneId,
      isCompleted: isCompleted ?? this.isCompleted,
      completionDate: completionDate ?? this.completionDate,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'group_id': groupId,
      'milestone_id': milestoneId,
      'is_completed': isCompleted ? 1 : 0,
      'completion_date': completionDate,
      'remarks': remarks,
    };
  }

  factory GroupMilestoneStatus.fromMap(Map<String, dynamic> map) {
    return GroupMilestoneStatus(
      id: map['id'] as int,
      groupId: map['group_id'] as int,
      milestoneId: map['milestone_id'] as int,
      isCompleted: (map['is_completed'] as int?) == 1,
      completionDate: (map['completion_date'] as String?) ?? '',
      remarks: (map['remarks'] as String?) ?? '',
    );
  }
}
