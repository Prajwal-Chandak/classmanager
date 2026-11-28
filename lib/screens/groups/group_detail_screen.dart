import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../providers/groups_provider.dart';
import '../../models/group_model.dart';
import '../../models/student.dart';
import '../../theme/app_colors.dart';
import '../../widgets/groups/milestones_dialog.dart';
import '../../widgets/groups/evaluation_dialog.dart';

class GroupDetailScreen extends StatefulWidget {
  final int groupId;

  const GroupDetailScreen({Key? key, required this.groupId}) : super(key: key);

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _problemController;
  late TextEditingController _guideController;
  late TextEditingController _notesController;

  bool _isEditingDetails = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _problemController = TextEditingController();
    _guideController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _problemController.dispose();
    _guideController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncControllers(GroupModel g) {
    if (!_isEditingDetails) {
      _titleController.text = g.projectTitle;
      _problemController.text = g.problemStatement;
      _guideController.text = g.facultyGuide;
      _notesController.text = g.notes;
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<GroupsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final group = prov.groups.firstWhere(
      (g) => g.id == widget.groupId,
      orElse: () => GroupModel(
        id: 0,
        activityId: 0,
        groupNumber: 0,
        name: 'Group',
        createdAt: '',
        updatedAt: '',
      ),
    );

    if (group.id == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group Details')),
        body: const Center(child: Text('Group not found')),
      );
    }

    _syncControllers(group);
    final leader = group.leader;

    return Scaffold(
      appBar: AppBar(
        title: Text('${group.name} (#${group.groupNumber})'),
        actions: [
          IconButton(
            icon: Icon(_isEditingDetails ? Icons.check : Icons.edit_outlined),
            tooltip: _isEditingDetails ? 'Save Details' : 'Edit Details',
            onPressed: () {
              if (_isEditingDetails) {
                prov.updateGroupDetails(group.copyWith(
                  projectTitle: _titleController.text.trim(),
                  problemStatement: _problemController.text.trim(),
                  facultyGuide: _guideController.text.trim(),
                  notes: _notesController.text.trim(),
                ));
              }
              setState(() => _isEditingDetails = !_isEditingDetails);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'delete') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Group?'),
                    content: Text('Delete ${group.name} and unassign its members?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () {
                          Navigator.pop(ctx);
                          prov.deleteGroup(group.id);
                          Navigator.pop(context);
                        },
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete Group', style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner card with Status & Progress
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        group.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      // Status dropdown
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: group.status,
                          isDense: true,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          onChanged: (newSt) {
                            if (newSt != null) {
                              prov.updateGroupDetails(group.copyWith(status: newSt));
                            }
                          },
                          items: GroupModel.statuses
                              .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: group.progressPct / 100.0,
                            minHeight: 6,
                            backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${group.progressPct.toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Project Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PROJECT INFORMATION',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  if (_isEditingDetails) ...[
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Project Title'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _guideController,
                      decoration: const InputDecoration(labelText: 'Faculty Guide / Mentor'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _problemController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Problem Statement & Scope'),
                    ),
                  ] else ...[
                    _buildInfoRow('Project Title',
                        group.projectTitle.isNotEmpty ? group.projectTitle : 'Not specified yet'),
                    const SizedBox(height: 8),
                    _buildInfoRow('Faculty Guide',
                        group.facultyGuide.isNotEmpty ? group.facultyGuide : 'Not assigned yet'),
                    const SizedBox(height: 8),
                    _buildInfoRow('Problem Statement',
                        group.problemStatement.isNotEmpty ? group.problemStatement : 'None added'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Team Members Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TEAM MEMBERS (${group.memberCount})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      TextButton.icon(
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        icon: const Icon(Icons.person_add, size: 16),
                        label: const Text('Add Member'),
                        onPressed: () => _showAddMemberDialog(context, prov, group),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (group.members.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No students assigned yet.', style: TextStyle(fontStyle: FontStyle.italic)),
                    )
                  else
                    for (final m in group.members) ...[
                      () {
                        final isLeader = m.isLeader || m.studentId == group.leaderStudentId;
                        final name = m.student?.name ?? 'Student ${m.studentId}';
                        final usn = m.student?.usn ?? '';

                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 16,
                            backgroundColor: isLeader ? const Color(0xFFFEF08A) : AppColors.primary.withOpacity(0.12),
                            child: Icon(
                              isLeader ? Icons.star : Icons.person_outline,
                              size: 16,
                              color: isLeader ? const Color(0xFFCA8A04) : AppColors.primary,
                            ),
                          ),
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                          subtitle: Text(usn, style: const TextStyle(fontSize: 11.5)),
                          trailing: PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'leader') {
                                prov.setLeader(group.id, m.studentId);
                              } else if (val == 'remove') {
                                prov.removeStudentFromGroup(group.id, m.studentId);
                              }
                            },
                            itemBuilder: (ctx) => [
                              if (!isLeader)
                                const PopupMenuItem(
                                  value: 'leader',
                                  child: Text('Set as Leader'),
                                ),
                              const PopupMenuItem(
                                value: 'remove',
                                child: Text('Remove from Group', style: TextStyle(color: AppColors.danger)),
                              ),
                            ],
                          ),
                        );
                      }(),
                    ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Milestones & Evaluations Quick Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.checklist, size: 18),
                  label: const Text('Milestones'),
                  onPressed: () {
                    MilestonesDialog.show(
                      context: context,
                      group: group,
                      milestones: prov.milestones,
                      milestoneStatuses: prov.milestoneStatuses,
                      onToggleMilestone: (gid, mid, completed) {
                        prov.toggleGroupMilestone(gid, mid, completed);
                      },
                      onAddMilestone: (m) => prov.addMilestone(m),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.grading, size: 18),
                  label: const Text('Evaluation Marks'),
                  onPressed: () {
                    EvaluationDialog.show(
                      context: context,
                      group: group,
                      criteria: prov.criteria,
                      scores: prov.scores,
                      onSaveScore: (cId, gId, marks, rem) {
                        prov.setScore(criteriaId: cId, groupId: gId, marks: marks, remarks: rem);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Notes & Links Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('MEETING NOTES & REMARKS',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 8),
                  if (_isEditingDetails)
                    TextField(
                      controller: _notesController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Enter meeting notes, mentor feedback, next steps...',
                      ),
                    )
                  else
                    Text(
                      group.notes.isNotEmpty ? group.notes : 'No notes recorded for this team yet.',
                      style: TextStyle(
                        fontSize: 13,
                        color: group.notes.isEmpty ? Colors.grey : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
      ],
    );
  }

  void _showAddMemberDialog(BuildContext context, GroupsProvider prov, GroupModel group) {
    final unassigned = prov.unassignedStudents;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add Member to ${group.name}'),
        content: SizedBox(
          width: double.maxFinite,
          child: unassigned.isEmpty
              ? const Text('All students in the class are already assigned to groups!')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: unassigned.length,
                  itemBuilder: (c, idx) {
                    final s = unassigned[idx];
                    return ListTile(
                      title: Text(s.name, style: const TextStyle(fontSize: 13.5)),
                      subtitle: Text(s.usn, style: const TextStyle(fontSize: 11.5)),
                      trailing: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                      onTap: () {
                        Navigator.pop(ctx);
                        prov.addStudentsToGroup(group.id, [s.id]);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
