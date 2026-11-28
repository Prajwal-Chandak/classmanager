import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/milestone_model.dart';
import '../../theme/app_colors.dart';

class MilestonesDialog extends StatefulWidget {
  final GroupModel group;
  final List<ActivityMilestone> milestones;
  final Map<String, GroupMilestoneStatus> milestoneStatuses;
  final Function(int groupId, int milestoneId, bool isCompleted) onToggleMilestone;
  final Function(ActivityMilestone newMilestone) onAddMilestone;

  const MilestonesDialog({
    Key? key,
    required this.group,
    required this.milestones,
    required this.milestoneStatuses,
    required this.onToggleMilestone,
    required this.onAddMilestone,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required GroupModel group,
    required List<ActivityMilestone> milestones,
    required Map<String, GroupMilestoneStatus> milestoneStatuses,
    required Function(int groupId, int milestoneId, bool isCompleted) onToggleMilestone,
    required Function(ActivityMilestone newMilestone) onAddMilestone,
  }) {
    return showDialog(
      context: context,
      builder: (context) => MilestonesDialog(
        group: group,
        milestones: milestones,
        milestoneStatuses: milestoneStatuses,
        onToggleMilestone: onToggleMilestone,
        onAddMilestone: onAddMilestone,
      ),
    );
  }

  @override
  State<MilestonesDialog> createState() => _MilestonesDialogState();
}

class _MilestonesDialogState extends State<MilestonesDialog> {
  final TextEditingController _newMilestoneController = TextEditingController();

  @override
  void dispose() {
    _newMilestoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int completedCount = 0;
    for (final m in widget.milestones) {
      if (widget.milestoneStatuses['${widget.group.id}-${m.id}']?.isCompleted == true) {
        completedCount++;
      }
    }
    final pct = widget.milestones.isNotEmpty
        ? (completedCount / widget.milestones.length * 100).toInt()
        : 0;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${widget.group.name} Milestones',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$pct% Done',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            widget.group.projectTitle.isNotEmpty
                ? widget.group.projectTitle
                : 'Project Milestone Tracking',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.milestones.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No milestones defined for this activity yet.'),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.milestones.length,
                  itemBuilder: (ctx, idx) {
                    final m = widget.milestones[idx];
                    final status = widget.milestoneStatuses['${widget.group.id}-${m.id}'];
                    final isDone = status?.isCompleted ?? false;

                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isDone,
                      title: Text(
                        m.title,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                          color: isDone ? Colors.grey : null,
                        ),
                      ),
                      subtitle: m.targetDate.isNotEmpty
                          ? Text('Due: ${m.targetDate}', style: const TextStyle(fontSize: 11))
                          : null,
                      onChanged: (val) {
                        widget.onToggleMilestone(widget.group.id, m.id, val ?? false);
                        setState(() {});
                      },
                    );
                  },
                ),
              const Divider(),
              // Add custom milestone input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newMilestoneController,
                      decoration: const InputDecoration(
                        hintText: 'Add new milestone...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add_circle, color: AppColors.primary),
                    onPressed: () {
                      final title = _newMilestoneController.text.trim();
                      if (title.isNotEmpty) {
                        widget.onAddMilestone(ActivityMilestone(
                          id: 0,
                          activityId: widget.group.activityId,
                          title: title,
                          displayOrder: widget.milestones.length + 1,
                        ));
                        _newMilestoneController.clear();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
