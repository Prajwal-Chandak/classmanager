import 'package:flutter/material.dart';
import '../models/report_data.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';

class StatsCard extends StatelessWidget {
  final TaskModel? currentTask;
  final TaskStats stats;

  const StatsCard({
    Key? key,
    required this.currentTask,
    required this.stats,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    if (currentTask == null) return const SizedBox.shrink();

    final task = currentTask!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Task name, date & completion percentage
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              task.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              task.type == 'check' ? 'Checkbox' : 'Dropdown',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Date: ${task.date} · Default: ${task.defaultOption}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Circular Progress Indicator
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: CircularProgressIndicator(
                        value: stats.totalStudents > 0
                            ? (stats.completionPercentage / 100)
                            : 0,
                        backgroundColor: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.success),
                        strokeWidth: 5,
                      ),
                    ),
                    Text(
                      '${stats.completionPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Linear Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: stats.totalStudents > 0
                    ? (stats.completionPercentage / 100)
                    : 0,
                minHeight: 6,
                backgroundColor: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurface,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.success),
              ),
            ),
            const SizedBox(height: 14),
            // Status breakdown chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Total Card
                  _buildStatPill(
                    context,
                    label: 'Total',
                    value: '${stats.totalStudents}',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  // Individual Options Breakdown
                  for (int i = 0; i < task.options.length; i++) ...[
                    () {
                      final opt = task.options[i];
                      final count = stats.statusCounts[opt] ?? 0;
                      final col = AppColors.getStatusColor(
                          opt, i, task.type, isDark);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildStatPill(
                          context,
                          label: opt,
                          value: '$count',
                          color: col,
                        ),
                      );
                    }(),
                  ],
                  // Comments Stat
                  if (stats.commentsCount > 0)
                    _buildStatPill(
                      context,
                      label: 'Remarks',
                      value: '${stats.commentsCount}',
                      color: AppColors.accent,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.getStatusBgColor(color, isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
