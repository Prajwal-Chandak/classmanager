import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../models/task_model.dart';
import '../models/student.dart';
import '../services/pdf_service.dart';
import '../services/print_share_service.dart';
import '../theme/app_colors.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  TaskModel? _selectedTask;

  void _exportTaskPdf(BuildContext context, ClassTrackerProvider provider,
      TaskModel task) async {
    try {
      final pdfBytes = await PdfService.generateReportPdf(
        classInfo: provider.classInfo,
        students: provider.allStudents,
        tasks: provider.allTasks,
        currentTask: task,
        allRecords: provider.allRecords,
        options: const PdfExportOptions(
          allTasks: false,
          pendingOnly: false,
          singlePageTwoHalves: true,
        ),
      );

      final cleanName = task.name.replaceAll(RegExp(r'\W+'), '_');
      final fileName = 'Class_III-D_${cleanName}_History.pdf';

      await PrintShareService.sharePdf(
        pdfBytes: pdfBytes,
        fileName: fileName,
        textSummary: PrintShareService.generateWhatsAppSummary(
          classInfo: provider.classInfo,
          students: provider.allStudents,
          targetTasks: [task],
          allRecords: provider.allRecords,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasks = provider.allTasks;

    if (_selectedTask != null) {
      final task = _selectedTask!;
      final records = provider.allRecords[task.id] ?? {};
      final students = provider.allStudents;

      return Scaffold(
        appBar: AppBar(
          title: Text('${task.name} (${task.date})'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => _selectedTask = null),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Export PDF',
              onPressed: () => _exportTaskPdf(context, provider, task),
            ),
          ],
        ),
        body: Column(
          children: [
            // Header Action to Switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${students.length} Student Records',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: const Text('Make Current Task'),
                    onPressed: () {
                      provider.switchTask(task.id);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            // Student Status Breakdown Table
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: students.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final student = students[index];
                  final rec = records[student.id];
                  final status = rec?.status ?? task.defaultOption;
                  final comment = rec?.comment ?? '';
                  final optIdx = task.options.indexOf(status);
                  final col = AppColors.getStatusColor(
                      status, optIdx, task.type, isDark);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                student.usn,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                              if (comment.isNotEmpty)
                                Text(
                                  '💬 $comment',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.getStatusBgColor(col, isDark),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: col.withOpacity(0.3)),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: col,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('History – All Tasks'),
      ),
      body: tasks.isEmpty
          ? const Center(child: Text('No task history available'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final records = provider.allRecords[task.id] ?? {};
                final isCurrent = task.id == provider.currentTask?.id;

                final counts = <String, int>{};
                for (final opt in task.options) {
                  counts[opt] = 0;
                }
                int commentsCount = 0;
                for (final s in provider.allStudents) {
                  final status = records[s.id]?.status ?? task.defaultOption;
                  counts[status] = (counts[status] ?? 0) + 1;
                  if (records[s.id]?.comment.isNotEmpty == true) {
                    commentsCount++;
                  }
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            task.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'CURRENT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${task.date} · ${task.type == "check" ? "Checkbox" : "Dropdown"}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (int i = 0; i < task.options.length; i++) ...[
                              () {
                                final opt = task.options[i];
                                final count = counts[opt] ?? 0;
                                final col = AppColors.getStatusColor(
                                    opt, i, task.type, isDark);
                                return Text(
                                  '$opt: $count',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: col,
                                  ),
                                );
                              }(),
                            ],
                            if (commentsCount > 0)
                              Text(
                                '· 💬 $commentsCount remarks',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      setState(() => _selectedTask = task);
                    },
                  ),
                );
              },
            ),
    );
  }
}
