class TaskStats {
  final int totalStudents;
  final Map<String, int> statusCounts;
  final int commentsCount;
  final double completionPercentage;

  const TaskStats({
    required this.totalStudents,
    required this.statusCounts,
    required this.commentsCount,
    required this.completionPercentage,
  });

  int get completedCount =>
      statusCounts.isNotEmpty ? (statusCounts.values.first) : 0;
  int get pendingCount => totalStudents - completedCount;
}

class StudentOverview {
  final int studentId;
  final String studentName;
  final String usn;
  final int totalTasksTracked;
  final int completedTasks;
  final int pendingTasks;

  const StudentOverview({
    required this.studentId,
    required this.studentName,
    required this.usn,
    required this.totalTasksTracked,
    required this.completedTasks,
    required this.pendingTasks,
  });

  double get attendanceRate => totalTasksTracked > 0
      ? (completedTasks / totalTasksTracked) * 100
      : 100.0;
}
