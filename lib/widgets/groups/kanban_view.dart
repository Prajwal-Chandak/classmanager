import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';

class KanbanView extends StatelessWidget {
  final List<GroupModel> groups;
  final Function(int groupId, String newStatus) onUpdateStatus;
  final Function(GroupModel group) onOpenGroup;

  const KanbanView({
    Key? key,
    required this.groups,
    required this.onUpdateStatus,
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: GroupModel.statuses.map((status) {
          final columnGroups = groups.where((g) => g.status == status).toList();
          final colColor = _getStatusColor(status, isDark);

          return Container(
            width: 260,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Column Header
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          status,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.getStatusBgColor(colColor, isDark),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${columnGroups.length}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: colColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Group Cards List
                if (columnGroups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'No groups in this stage',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontStyle: FontStyle.italic,
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(8),
                    itemCount: columnGroups.length,
                    itemBuilder: (context, idx) {
                      final g = columnGroups[idx];
                      final leader = g.leader;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                        child: InkWell(
                          onTap: () => onOpenGroup(g),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      g.name,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '#${g.groupNumber}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                if (g.projectTitle.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    g.projectTitle,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.people_outline, size: 14),
                                    const SizedBox(width: 4),
                                    Text('${g.memberCount} members', style: const TextStyle(fontSize: 11)),
                                    const Spacer(),
                                    if (leader != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.star, size: 12, color: Color(0xFFEAB308)),
                                          const SizedBox(width: 2),
                                          Text(
                                            leader.student?.name.split(' ').first ?? 'Leader',
                                            style: const TextStyle(fontSize: 10.5),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: g.progressPct / 100.0,
                                    minHeight: 4,
                                    backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    PopupMenuButton<String>(
                                      onSelected: (newSt) => onUpdateStatus(g.id, newSt),
                                      itemBuilder: (ctx) => GroupModel.statuses
                                          .where((st) => st != g.status)
                                          .map((st) => PopupMenuItem(value: st, child: Text('Move to $st')))
                                          .toList(),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text('Move', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                                            Icon(Icons.arrow_drop_down, size: 12),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
