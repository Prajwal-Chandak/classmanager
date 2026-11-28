import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/task_model.dart';
import '../models/task_record.dart';
import '../theme/app_colors.dart';

class StudentTile extends StatelessWidget {
  final int index;
  final Student student;
  final TaskModel task;
  final TaskRecord? record;
  final VoidCallback onToggleStatus;
  final ValueChanged<String> onSelectStatus;
  final VoidCallback onOpenComments;
  final VoidCallback onEditStudent;

  const StudentTile({
    Key? key,
    required this.index,
    required this.student,
    required this.task,
    required this.record,
    required this.onToggleStatus,
    required this.onSelectStatus,
    required this.onOpenComments,
    required this.onEditStudent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = record?.status ?? task.defaultOption;
    final comment = record?.comment ?? '';
    final hasComment = comment.isNotEmpty;

    final optionIndex = task.options.indexOf(status);
    final statusColor =
        AppColors.getStatusColor(status, optionIndex, task.type, isDark);

    final isFirstOption =
        task.options.isNotEmpty && status == task.options.first;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left status color indicator bar
              Container(
                width: 5,
                color: statusColor,
              ),
              // Index number
              Container(
                width: 38,
                alignment: Alignment.center,
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                  ),
                ),
              ),
              // Interactive Checkbox / Dropdown Control
              if (task.type == 'check')
                InkWell(
                  onTap: onToggleStatus,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Center(
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isFirstOption
                              ? AppColors.success
                              : (isDark
                                  ? AppColors.darkSurface
                                  : AppColors.lightSurface),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isFirstOption
                                ? AppColors.success
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                            width: 1.5,
                          ),
                        ),
                        child: isFirstOption
                            ? const Icon(
                                Icons.check,
                                size: 18,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.getStatusBgColor(statusColor, isDark),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: statusColor.withOpacity(0.4),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: task.options.contains(status)
                            ? status
                            : task.options.first,
                        isDense: true,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: statusColor,
                          size: 18,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                        onChanged: (newVal) {
                          if (newVal != null) onSelectStatus(newVal);
                        },
                        items: task.options.map((opt) {
                          final optIdx = task.options.indexOf(opt);
                          final optColor = AppColors.getStatusColor(
                              opt, optIdx, task.type, isDark);
                          return DropdownMenuItem<String>(
                            value: opt,
                            child: Text(
                              opt,
                              style: TextStyle(
                                color: optColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              // Student Info (Tap to open comments or status toggle)
              Expanded(
                child: InkWell(
                  onTap: onOpenComments,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          student.name,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              student.usn,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                            if (task.type == 'check') ...[
                              Text(
                                ' · $status',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (hasComment) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 11,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    comment,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              // Actions: Comment button & Edit button
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(
                      hasComment
                          ? Icons.chat_bubble
                          : Icons.chat_bubble_outline,
                      size: 18,
                      color: hasComment
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted),
                    ),
                    onPressed: onOpenComments,
                    tooltip: 'Remarks / Comments',
                    splashRadius: 18,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                    onPressed: onEditStudent,
                    tooltip: 'Edit Student',
                    splashRadius: 18,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
