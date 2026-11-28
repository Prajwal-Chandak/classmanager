import 'package:flutter/material.dart';
import '../../models/student.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';

class StudentAllocationView extends StatefulWidget {
  final List<Student> students;
  final List<GroupModel> groups;
  final Function(int studentId, int targetGroupId) onAssignStudent;
  final Function(int groupId, int studentId) onRemoveStudent;

  const StudentAllocationView({
    Key? key,
    required this.students,
    required this.groups,
    required this.onAssignStudent,
    required this.onRemoveStudent,
  }) : super(key: key);

  @override
  State<StudentAllocationView> createState() => _StudentAllocationViewState();
}

class _StudentAllocationViewState extends State<StudentAllocationView> {
  String _filter = 'All'; // 'All', 'Assigned', 'Unassigned'
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Create lookup mapping: studentId -> GroupModel
    final studentGroupMap = <int, GroupModel>{};
    final studentLeaderMap = <int, bool>{};

    for (final g in widget.groups) {
      for (final m in g.members) {
        studentGroupMap[m.studentId] = g;
        if (m.isLeader || m.studentId == g.leaderStudentId) {
          studentLeaderMap[m.studentId] = true;
        }
      }
    }

    final assignedCount = studentGroupMap.length;
    final unassignedCount = widget.students.length - assignedCount;

    var filtered = widget.students.where((s) {
      final isAssigned = studentGroupMap.containsKey(s.id);
      if (_filter == 'Assigned' && !isAssigned) return false;
      if (_filter == 'Unassigned' && isAssigned) return false;

      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final matchesName = s.name.toLowerCase().contains(q);
        final matchesUsn = s.usn.toLowerCase().contains(q);
        return matchesName || matchesUsn;
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Filter bar & counts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              // Search input
              TextField(
                onChanged: (val) => setState(() => _query = val.trim()),
                decoration: const InputDecoration(
                  hintText: 'Search student name or USN...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              // Segmented Filter Chips
              Row(
                children: [
                  ChoiceChip(
                    label: Text('All (${widget.students.length})'),
                    selected: _filter == 'All',
                    onSelected: (_) => setState(() => _filter = 'All'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Assigned ($assignedCount)'),
                    selected: _filter == 'Assigned',
                    onSelected: (_) => setState(() => _filter = 'Assigned'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Unassigned ($unassignedCount)'),
                    selected: _filter == 'Unassigned',
                    onSelected: (_) => setState(() => _filter = 'Unassigned'),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Students List
        Expanded(
          child: filtered.isEmpty
              ? const Center(child: Text('No students match filter'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final student = filtered[index];
                    final assignedGroup = studentGroupMap[student.id];
                    final isLeader = studentLeaderMap[student.id] ?? false;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: assignedGroup != null
                              ? AppColors.primary.withOpacity(0.12)
                              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: assignedGroup != null
                                  ? AppColors.primary
                                  : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            if (isLeader) ...[
                              const Icon(Icons.star, size: 14, color: Color(0xFFEAB308)),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                student.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          student.usn,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                        trailing: assignedGroup != null
                            ? PopupMenuButton<String>(
                                onSelected: (val) {
                                  if (val == 'remove') {
                                    widget.onRemoveStudent(assignedGroup.id, student.id);
                                  } else if (val.startsWith('move_')) {
                                    final targetGid = int.parse(val.replaceFirst('move_', ''));
                                    widget.onAssignStudent(student.id, targetGid);
                                  }
                                },
                                itemBuilder: (ctx) => [
                                  PopupMenuItem(
                                    enabled: false,
                                    child: Text(
                                      'Current: ${assignedGroup.name}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const PopupMenuDivider(),
                                  for (final g in widget.groups.where((item) => item.id != assignedGroup.id))
                                    PopupMenuItem(
                                      value: 'move_${g.id}',
                                      child: Text('Move to ${g.name}'),
                                    ),
                                  const PopupMenuDivider(),
                                  const PopupMenuItem(
                                    value: 'remove',
                                    child: Text('Remove from Group',
                                        style: TextStyle(color: AppColors.danger)),
                                  ),
                                ],
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isLeader
                                        ? (isDark ? const Color(0xFF312E81) : const Color(0xFFEEF2FF))
                                        : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isLeader ? AppColors.primary : Colors.transparent,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${assignedGroup.name} (#${assignedGroup.groupNumber})',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: isLeader ? AppColors.primary : null,
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down, size: 14),
                                    ],
                                  ),
                                ),
                              )
                            : PopupMenuButton<int>(
                                onSelected: (targetGid) {
                                  widget.onAssignStudent(student.id, targetGid);
                                },
                                itemBuilder: (ctx) => widget.groups.isEmpty
                                    ? [
                                        const PopupMenuItem(
                                          enabled: false,
                                          child: Text('Create a group first'),
                                        )
                                      ]
                                    : widget.groups
                                        .map(
                                          (g) => PopupMenuItem(
                                            value: g.id,
                                            child: Text('Assign to ${g.name}'),
                                          ),
                                        )
                                        .toList(),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.getStatusBgColor(AppColors.danger, isDark),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.danger.withOpacity(0.3),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '+ Assign',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                      Icon(Icons.arrow_drop_down, size: 14, color: AppColors.danger),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
