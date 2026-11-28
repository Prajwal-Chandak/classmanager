import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../providers/theme_provider.dart';
import '../models/task_model.dart';
import '../models/student.dart';
import '../widgets/stats_card.dart';
import '../widgets/student_tile.dart';
import '../widgets/comment_dialog.dart';
import '../widgets/task_dialog.dart';
import '../widgets/student_dialog.dart';
import '../widgets/pdf_options_sheet.dart';
import '../theme/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final curTask = provider.currentTask;
    final displayedStudents = provider.displayedStudents;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Premium Hero Header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                bottom: 24,
                left: 20,
                right: 20,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${provider.classInfo.className} – Class Tracker",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          themeProvider.isDarkMode
                              ? Icons.light_mode
                              : Icons.dark_mode,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => themeProvider.toggleTheme(),
                        tooltip: 'Toggle Theme',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${provider.classInfo.institution} · ${provider.classInfo.department}",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${provider.classInfo.block} · ${provider.classInfo.room}",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Interactive Body
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Task Switcher Chips
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final task in provider.allTasks)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(task.name),
                                      selected: curTask?.id == task.id,
                                      onSelected: (_) =>
                                          provider.switchTask(task.id),
                                    ),
                                  ),
                                ActionChip(
                                  avatar: const Icon(Icons.add, size: 16),
                                  label: const Text('New Task'),
                                  onPressed: () {
                                    TaskDialog.show(
                                      context: context,
                                      canDelete: false,
                                      onSave: (newTask) =>
                                          provider.createTask(newTask),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${provider.allStudents.length} Students Enrolled',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                              Row(
                                children: [
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(Icons.edit, size: 14),
                                    label: const Text('Edit Task',
                                        style: TextStyle(fontSize: 12)),
                                    onPressed: curTask != null
                                        ? () {
                                            TaskDialog.show(
                                              context: context,
                                              existingTask: curTask,
                                              canDelete:
                                                  provider.allTasks.length > 1,
                                              onSave: (t) =>
                                                  provider.updateTask(t),
                                              onDelete: () =>
                                                  provider.deleteTask(curTask.id),
                                            );
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Current Task Live Stats Card
                    StatsCard(
                      currentTask: curTask,
                      stats: provider.currentStats,
                    ),
                    const SizedBox(height: 10),

                    // Search, Filter and Actions Bar
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          // Search field
                          TextField(
                            controller: _searchController,
                            onChanged: (val) => provider.setSearchQuery(val),
                            decoration: InputDecoration(
                              hintText: '🔍 Search name, USN or comment...',
                              prefixIcon:
                                  const Icon(Icons.search, size: 20),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        provider.setSearchQuery('');
                                      },
                                    )
                                  : null,
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Sort & Filter dropdowns
                          Row(
                            children: [
                              // Sort dropdown
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : AppColors.lightSurface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder,
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: provider.sortBy,
                                      isDense: true,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                      items: const [
                                        DropdownMenuItem(
                                            value: 'o',
                                            child: Text('Sort: Original')),
                                        DropdownMenuItem(
                                            value: 'u',
                                            child: Text('Sort: USN')),
                                        DropdownMenuItem(
                                            value: 'n',
                                            child: Text('Sort: Name')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          provider.setSortBy(val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Filter dropdown
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : AppColors.lightSurface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.lightBorder,
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: provider.filterStatus,
                                      isDense: true,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                      items: [
                                        const DropdownMenuItem(
                                            value: '*',
                                            child: Text('Show: Everyone')),
                                        const DropdownMenuItem(
                                            value: '!',
                                            child: Text('Show: With remarks')),
                                        if (curTask != null)
                                          for (final opt in curTask.options)
                                            DropdownMenuItem(
                                                value: opt,
                                                child: Text('Show: $opt')),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) {
                                          provider.setFilterStatus(val);
                                        }
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Action buttons row
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.person_add, size: 16),
                                  label: const Text('Add Student'),
                                  onPressed: () {
                                    StudentDialog.show(
                                      context: context,
                                      onSave: (name, usn) =>
                                          provider.addStudent(name, usn),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Reset Task'),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Reset Task?'),
                                        content: Text(
                                            'Reset all recorded statuses and comments for "${curTask?.name}"?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx),
                                            child: const Text('Cancel'),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.danger,
                                            ),
                                            onPressed: () {
                                              provider.resetCurrentTaskRecords();
                                              Navigator.pop(ctx);
                                            },
                                            child: const Text('Reset'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Student List Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Students (${displayedStudents.length})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  if (curTask != null)
                    Text(
                      curTask.type == 'check'
                          ? 'Tap checkbox to toggle'
                          : 'Select status from dropdown',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Student List Items
          if (displayedStudents.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No matching students found',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (curTask != null)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final student = displayedStudents[index];
                    final record = provider.currentRecords[student.id];

                    return StudentTile(
                      index: index + 1,
                      student: student,
                      task: curTask,
                      record: record,
                      onToggleStatus: () =>
                          provider.toggleStudentStatus(student.id),
                      onSelectStatus: (st) =>
                          provider.setStudentStatus(student.id, st),
                      onOpenComments: () {
                        CommentDialog.show(
                          context: context,
                          student: student,
                          currentComment: record?.comment ?? '',
                          onSave: (c) =>
                              provider.setStudentComment(student.id, c),
                        );
                      },
                      onEditStudent: () {
                        StudentDialog.show(
                          context: context,
                          existingStudent: student,
                          onSave: (name, usn) =>
                              provider.updateStudent(student.id, name, usn),
                          onDelete: () => provider.deleteStudent(student.id),
                        );
                      },
                    );
                  },
                  childCount: displayedStudents.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Export / Print'),
        onPressed: () => PdfOptionsSheet.show(context),
      ),
    );
  }
}
