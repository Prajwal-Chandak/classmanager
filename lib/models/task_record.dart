class TaskRecord {
  final int? id;
  final int taskId;
  final int studentId;
  final String status;
  final String comment;
  final String? updatedAt;

  const TaskRecord({
    this.id,
    required this.taskId,
    required this.studentId,
    required this.status,
    this.comment = '',
    this.updatedAt,
  });

  TaskRecord copyWith({
    int? id,
    int? taskId,
    int? studentId,
    String? status,
    String? comment,
    String? updatedAt,
  }) {
    return TaskRecord(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      studentId: studentId ?? this.studentId,
      status: status ?? this.status,
      comment: comment ?? this.comment,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'task_id': taskId,
      'student_id': studentId,
      'status': status,
      'comment': comment,
      'updated_at': updatedAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory TaskRecord.fromMap(Map<String, dynamic> map) {
    return TaskRecord(
      id: map['id'] as int?,
      taskId: map['task_id'] as int,
      studentId: map['student_id'] as int,
      status: (map['status'] as String?) ?? '',
      comment: (map['comment'] as String?) ?? '',
      updatedAt: map['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory TaskRecord.fromJson(Map<String, dynamic> json) =>
      TaskRecord.fromMap(json);
}
