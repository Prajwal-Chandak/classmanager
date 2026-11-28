class ActivityHistoryModel {
  final int id;
  final int activityId;
  final String actionType;
  final String description;
  final String timestamp;

  const ActivityHistoryModel({
    required this.id,
    required this.activityId,
    required this.actionType,
    required this.description,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'action_type': actionType,
      'description': description,
      'timestamp': timestamp,
    };
  }

  factory ActivityHistoryModel.fromMap(Map<String, dynamic> map) {
    return ActivityHistoryModel(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      actionType: map['action_type'] as String,
      description: map['description'] as String,
      timestamp: map['timestamp'] as String,
    );
  }
}
