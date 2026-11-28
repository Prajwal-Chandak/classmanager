import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../models/task_model.dart';
import '../widgets/task_dialog.dart';
import '../theme/app_colors.dart';
import 'history_screen.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasks = provider.allTasks;
    final currentTask = provider.currentTask;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Task History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create Task',
            onPressed: () {
              TaskDialog.show(
                context: context,
                canDelete: false,
                onSave: (newTask) => provider.createTask(newTask),
              );
            },
          ),
        ],
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('No tasks created yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final isCurrent = task.id == currentTask?.id;
                final records = provider.allRecords[task.id] ?? {};

                final counts = <String, int>{};
                for (final opt in task.options) {
                  counts[opt] = 0;
                }
                for (final s in provider.allStudents) {
                  final status = records[s.id]?.status ?? task.defaultOption;
                  counts[status] = (counts[status] ?? 0) + 1;
                }

                final total = provider.allStudents.length;
                final completed = counts.isNotEmpty ? counts.values.first : 0;
                final percentage =
                    total > 0 ? ((completed / total) * 100).toInt() : 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isCurrent
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder),
                      width: isCurrent ? 2 : 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      task.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (isCurrent) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: const Text(
                                        'ACTIVE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Text(
                              task.date,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Input: ${task.type == "check" ? "Checkbox (2 states)" : "Dropdown"} · Default: ${task.defaultOption}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Linear completion bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: total > 0 ? (completed / total) : 0,
                            minHeight: 6,
                            backgroundColor: isDark
                                ? AppColors.darkSurface
                                : AppColors.lightSurface,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.success),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Status counts row
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (int i = 0; i < task.options.length; i++) ...[
                              () {
                                final opt = task.options[i];
                                final count = counts[opt] ?? 0;
                                final col = AppColors.getStatusColor(
                                    opt, i, task.type, isDark);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.getStatusBgColor(
                                        col, isDark),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$opt: $count',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: col,
                                    ),
                                  ),
                                );
                              }(),
                            ],
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$percentage% Done',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 6),
                        // Action buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!isCurrent)
                              TextButton.icon(
                                icon: const Icon(Icons.check_circle_outline,
                                    size: 16),
                                label: const Text('Set Active'),
                                onPressed: () => provider.switchTask(task.id),
                              ),
                            TextButton.icon(
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('Edit'),
                              onPressed: () {
                                TaskDialog.show(
                                  context: context,
                                  existingTask: task,
                                  canDelete: tasks.length > 1,
                                  onSave: (updated) =>
                                      provider.updateTask(updated),
                                  onDelete: () => provider.deleteTask(task.id),
                                );
                              },
                            ),
                            if (tasks.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AppColors.danger),
                                tooltip: 'Delete Task',
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Delete Task?'),
                                      content: Text(
                                          'Delete "${task.name}" and all of its recorded data?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.danger),
                                          onPressed: () {
                                            provider.deleteTask(task.id);
                                            Navigator.pop(ctx);
                                          },
                                          child: const Text('Delete'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
