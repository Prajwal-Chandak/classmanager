import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../widgets/pdf_options_sheet.dart';
import '../theme/app_colors.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final totalStudents = provider.allStudents.length;
    final tasks = provider.allTasks;

    int totalPossibleStatuses = totalStudents * tasks.length;
    int totalCompleted = 0;

    for (final t in tasks) {
      final records = provider.allRecords[t.id] ?? {};
      for (final s in provider.allStudents) {
        final st = records[s.id]?.status ?? t.defaultOption;
        if (st == t.options.first) {
          totalCompleted++;
        }
      }
    }

    final overallPercentage = totalPossibleStatuses > 0
        ? ((totalCompleted / totalPossibleStatuses) * 100).toInt()
        : 100;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export Report',
            onPressed: () => PdfOptionsSheet.show(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Class Identity Card
          Card(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.classInfo.className,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${provider.classInfo.institution} · ${provider.classInfo.department}',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  Text(
                    '${provider.classInfo.block} · ${provider.classInfo.room}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Overview 3-Box Stats
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  context,
                  title: 'Students',
                  value: '$totalStudents',
                  color: AppColors.primary,
                  icon: Icons.people_outline,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCard(
                  context,
                  title: 'Tasks',
                  value: '${tasks.length}',
                  color: AppColors.accent,
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricCard(
                  context,
                  title: 'Completion',
                  value: '$overallPercentage%',
                  color: AppColors.success,
                  icon: Icons.pie_chart_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Task Completion Breakdown
          const Text(
            'Task-Wise Status Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),

          for (final task in tasks) ...[
            () {
              final records = provider.allRecords[task.id] ?? {};
              final counts = <String, int>{};
              for (final opt in task.options) {
                counts[opt] = 0;
              }
              for (final s in provider.allStudents) {
                final st = records[s.id]?.status ?? task.defaultOption;
                counts[st] = (counts[st] ?? 0) + 1;
              }

              final completed = counts.isNotEmpty ? counts.values.first : 0;
              final pct =
                  totalStudents > 0 ? (completed / totalStudents) : 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            task.name,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${(pct * 100).toInt()}% Done',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          backgroundColor: isDark
                              ? AppColors.darkSurface
                              : AppColors.lightSurface,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.success),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (int i = 0; i < task.options.length; i++) ...[
                            () {
                              final opt = task.options[i];
                              final c = counts[opt] ?? 0;
                              final col = AppColors.getStatusColor(
                                  opt, i, task.type, isDark);
                              return Text(
                                '$opt: $c',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: col,
                                ),
                              );
                            }(),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }(),
          ],

          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.primary,
            ),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Export Consolidated Class PDF Report'),
            onPressed: () => PdfOptionsSheet.show(context),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
