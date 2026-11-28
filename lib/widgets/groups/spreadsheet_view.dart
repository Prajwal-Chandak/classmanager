import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/custom_column_model.dart';
import '../../theme/app_colors.dart';

class SpreadsheetView extends StatelessWidget {
  final List<GroupModel> groups;
  final List<CustomColumnModel> customColumns;
  final Map<String, String> columnValues;
  final Function(int groupId, String title) onUpdateTitle;
  final Function(int groupId, String status) onUpdateStatus;
  final Function(int columnId, int groupId, String value) onUpdateCustomValue;
  final Function(GroupModel group) onOpenGroup;

  const SpreadsheetView({
    Key? key,
    required this.groups,
    required this.customColumns,
    required this.columnValues,
    required this.onUpdateTitle,
    required this.onUpdateStatus,
    required this.onUpdateCustomValue,
    required this.onOpenGroup,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (groups.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No groups to display in spreadsheet view.'),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(
                isDark ? AppColors.darkSurface : AppColors.lightSurface,
              ),
              dataRowMinHeight: 48,
              dataRowMaxHeight: 64,
              columnSpacing: 20,
              horizontalMargin: 16,
              columns: [
                const DataColumn(label: Text('Grp #', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Group Name', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Project Title', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Leader', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Members', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Progress', style: TextStyle(fontWeight: FontWeight.bold))),
                const DataColumn(label: Text('Guide', style: TextStyle(fontWeight: FontWeight.bold))),
                for (final col in customColumns.where((c) => c.isVisible && c.scope == 'group'))
                  DataColumn(
                    label: Text(
                      col.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
              rows: groups.map((g) {
                final leader = g.leader;
                final membersSummary = g.members
                    .map((m) => m.student != null
                        ? '${m.student!.name.split(" ").first}'
                        : '${m.studentId}')
                    .join(', ');

                return DataRow(
                  cells: [
                    // Grp #
                    DataCell(
                      Text('${g.groupNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () => onOpenGroup(g),
                    ),
                    // Group Name
                    DataCell(
                      Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () => onOpenGroup(g),
                    ),
                    // Project Title (Tap to edit)
                    DataCell(
                      Container(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Text(
                          g.projectTitle.isNotEmpty ? g.projectTitle : 'Tap to add title',
                          style: TextStyle(
                            fontStyle: g.projectTitle.isEmpty ? FontStyle.italic : FontStyle.normal,
                            color: g.projectTitle.isEmpty
                                ? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted)
                                : null,
                            fontSize: 12.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      onTap: () => _editProjectTitleDialog(context, g),
                    ),
                    // Leader
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (leader != null) const Icon(Icons.star, size: 12, color: Color(0xFFEAB308)),
                          const SizedBox(width: 4),
                          Text(leader?.student?.name ?? 'None', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    // Members
                    DataCell(
                      Container(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          membersSummary.isNotEmpty ? membersSummary : '0 members',
                          style: const TextStyle(fontSize: 11.5),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      onTap: () => onOpenGroup(g),
                    ),
                    // Status (Dropdown)
                    DataCell(
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: g.status,
                          isDense: true,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                          onChanged: (newSt) {
                            if (newSt != null) onUpdateStatus(g.id, newSt);
                          },
                          items: GroupModel.statuses
                              .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                              .toList(),
                        ),
                      ),
                    ),
                    // Progress
                    DataCell(
                      Text('${g.progressPct.toStringAsFixed(0)}%',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    // Guide
                    DataCell(
                      Text(g.facultyGuide.isNotEmpty ? g.facultyGuide : '-',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    // Custom columns
                    for (final col in customColumns.where((c) => c.isVisible && c.scope == 'group'))
                      DataCell(
                        _buildCustomCell(context, col, g, isDark),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomCell(
      BuildContext context, CustomColumnModel col, GroupModel g, bool isDark) {
    final key = '${col.id}-${g.id}';
    final val = columnValues[key] ?? col.defaultValue;

    if (col.dataType == 'checkbox') {
      final isChecked = val == 'true' || val == '1' || val == 'yes';
      return Checkbox(
        value: isChecked,
        onChanged: (newVal) {
          onUpdateCustomValue(col.id, g.id, (newVal == true).toString());
        },
      );
    }

    if (col.dataType == 'dropdown' && col.options.isNotEmpty) {
      return DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: col.options.contains(val) ? val : col.options.first,
          isDense: true,
          style: TextStyle(
            fontSize: 11.5,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
          onChanged: (newVal) {
            if (newVal != null) onUpdateCustomValue(col.id, g.id, newVal);
          },
          items: col.options
              .map((opt) => DropdownMenuItem(value: opt, child: Text(opt)))
              .toList(),
        ),
      );
    }

    return InkWell(
      onTap: () => _editCustomValueDialog(context, col, g, val),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 120),
        child: Text(
          val.isNotEmpty ? val : '-',
          style: TextStyle(
            fontSize: 12,
            color: val.isEmpty ? (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted) : null,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  void _editProjectTitleDialog(BuildContext context, GroupModel group) {
    final controller = TextEditingController(text: group.projectTitle);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Project Title: ${group.name}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Enter project title...'),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              onUpdateTitle(group.id, controller.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editCustomValueDialog(
      BuildContext context, CustomColumnModel col, GroupModel group, String currentVal) {
    final controller = TextEditingController(text: currentVal);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit ${col.name}'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(hintText: 'Enter ${col.name.toLowerCase()}...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              onUpdateCustomValue(col.id, group.id, controller.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
