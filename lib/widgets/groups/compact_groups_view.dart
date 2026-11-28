import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';

class CompactGroupsView extends StatelessWidget {
  final List<GroupModel> groups;
  final Function(GroupModel group) onOpenGroup;

  const CompactGroupsView({
    Key? key,
    required this.groups,
    required this.onOpenGroup,
  }) : super(key: key);

  Color _getStatusColor(String status, bool isDark) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'submitted':
        return AppColors.success;
      case 'in progress':
        return AppColors.primary;
      case 'under review':
      case 'planning':
        return AppColors.warning;
      case 'not started':
      default:
        return isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (groups.isEmpty) {
      return const Center(child: Text('No groups to display'));
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: groups.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final g = groups[index];
        final leader = g.leader;
        final col = _getStatusColor(g.status, isDark);
        final membersNames = g.members
            .map((m) => m.student != null ? m.student!.name.split(" ").first : '${m.studentId}')
            .join(', ');

        return Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
          child: InkWell(
            onTap: () => onOpenGroup(g),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  // Number badge
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '#${g.groupNumber}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Name & Project / Members
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              g.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (g.projectTitle.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '• ${g.projectTitle}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (leader != null) ...[
                              const Icon(Icons.star, size: 12, color: Color(0xFFEAB308)),
                              const SizedBox(width: 3),
                              Text(
                                '${leader.student?.name.split(" ").first ?? "Leader"} (L)',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 6),
                              const Text('•', style: TextStyle(fontSize: 10)),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                '${g.memberCount} members: $membersNames',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Status Pill & Progress
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.getStatusBgColor(col, isDark),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          g.status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: col,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${g.progressPct.toStringAsFixed(0)}%',
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
