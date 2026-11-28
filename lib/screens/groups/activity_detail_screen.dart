import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../providers/groups_provider.dart';
import '../../models/activity_model.dart';
import '../../models/group_model.dart';
import '../../theme/app_colors.dart';
import '../../services/csv_service.dart';
import '../../widgets/groups/group_card.dart';
import '../../widgets/groups/spreadsheet_view.dart';
import '../../widgets/groups/kanban_view.dart';
import '../../widgets/groups/student_allocation_view.dart';
import '../../widgets/groups/compact_groups_view.dart';
import '../../widgets/groups/custom_column_dialog.dart';
import '../../widgets/groups/groups_pdf_sheet.dart';
import '../../widgets/groups/csv_import_dialog.dart';
import 'group_generator_screen.dart';
import 'group_detail_screen.dart';
import 'activity_form_screen.dart';

class ActivityDetailScreen extends StatefulWidget {
  final int activityId;

  const ActivityDetailScreen({Key? key, required this.activityId})
      : super(key: key);

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupsProvider>().selectActivity(widget.activityId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openGroup(GroupModel group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupDetailScreen(groupId: group.id),
      ),
    );
  }

  void _exportCsv(GroupsProvider prov) async {
    try {
      final csv = CsvService.exportGroupsCsv(
        activity: prov.currentActivity!,
        groups: prov.groups,
        customColumns: prov.customColumns,
        columnValues: prov.columnValues,
      );
      final tempDir = await getTemporaryDirectory();
      final cleanName = prov.currentActivity!.name.replaceAll(RegExp(r'\W+'), '_');
      final file = File('${tempDir.path}/$cleanName\_groups.csv');
      await file.writeAsString(csv);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv', name: '$cleanName\_groups.csv')],
        subject: '${prov.currentActivity!.name} Groups CSV',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('CSV export failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<GroupsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activity = prov.currentActivity;
    if (activity == null || prov.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final groups = prov.displayedGroups;

    return Scaffold(
      appBar: AppBar(
        title: Text(activity.name),
        actions: [
          IconButton(
            icon: Icon(activity.isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            tooltip: activity.isPinned ? 'Unpin' : 'Pin',
            onPressed: () => prov.togglePinActivity(activity.id),
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Export PDF',
            onPressed: () => GroupsPdfSheet.show(context),
          ),
          PopupMenuButton<String>(
            onSelected: (val) {
              if (val == 'edit') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ActivityFormScreen(
                      existingActivity: activity,
                      onSave: (updated, _) => prov.updateActivity(updated),
                    ),
                  ),
                );
              } else if (val == 'export_csv') {
                _exportCsv(prov);
              } else if (val == 'import_csv') {
                CsvImportDialog.show(
                  context: context,
                  students: prov.allStudents,
                  onConfirmImport: (allocs) => prov.applyImportedAllocations(allocs),
                );
              } else if (val == 'renumber') {
                prov.renumberGroups();
              } else if (val == 'archive') {
                prov.toggleArchiveActivity(activity.id);
                Navigator.pop(context);
              } else if (val == 'lock') {
                prov.toggleLockActivity(activity.id);
              } else if (val == 'delete') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Activity?'),
                    content: Text('Delete "${activity.name}" and all its teams and data?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () {
                          Navigator.pop(ctx);
                          prov.deleteActivity(activity.id);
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
              const PopupMenuItem(value: 'edit', child: Text('Edit Activity Details')),
              const PopupMenuItem(value: 'export_csv', child: Text('Export to CSV Spreadsheet')),
              const PopupMenuItem(value: 'import_csv', child: Text('Import Groups from CSV')),
              const PopupMenuItem(value: 'renumber', child: Text('Auto-Renumber Groups')),
              PopupMenuItem(
                value: 'lock',
                child: Text(activity.isLocked ? 'Unlock Activity' : 'Lock Activity (Read-Only)'),
              ),
              const PopupMenuItem(value: 'archive', child: Text('Archive Activity')),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete Activity', style: TextStyle(color: AppColors.danger)),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // View Switcher Bar (Tabs)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _viewChip('Groups', GroupViewMode.groups, Icons.view_agenda_outlined, prov),
                  const SizedBox(width: 8),
                  _viewChip('Table', GroupViewMode.spreadsheet, Icons.table_chart_outlined, prov),
                  const SizedBox(width: 8),
                  _viewChip('Students', GroupViewMode.students, Icons.people_outline, prov),
                  const SizedBox(width: 8),
                  _viewChip('Kanban', GroupViewMode.kanban, Icons.view_column_outlined, prov),
                  const SizedBox(width: 8),
                  _viewChip('Compact', GroupViewMode.compact, Icons.format_list_bulleted, prov),
                ],
              ),
            ),
          ),

          // Secondary Action Toolbar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => prov.setSearchQuery(val),
                    decoration: InputDecoration(
                      hintText: 'Search groups, titles, members...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                prov.setSearchQuery('');
                              },
                            )
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.view_column, size: 16),
                  label: Text('Columns (${prov.customColumns.length})', style: const TextStyle(fontSize: 12)),
                  onPressed: () {
                    CustomColumnDialog.show(
                      context: context,
                      activityId: activity.id,
                      onSave: (c) => prov.addCustomColumn(c),
                    );
                  },
                ),
              ],
            ),
          ),

          // Bulk Actions Floating Bar (if items selected)
          if (prov.selectedGroupIds.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  Text(
                    '${prov.selectedGroupIds.length} selected',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                  ),
                  const Spacer(),
                  // Bulk Status update
                  PopupMenuButton<String>(
                    onSelected: (st) => prov.bulkUpdateStatus(prov.selectedGroupIds.toList(), st),
                    itemBuilder: (ctx) => GroupModel.statuses
                        .map((st) => PopupMenuItem(value: st, child: Text('Set $st')))
                        .toList(),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('Change Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  // Bulk Delete
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                    tooltip: 'Delete Selected',
                    onPressed: () => prov.bulkDeleteGroups(prov.selectedGroupIds.toList()),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    tooltip: 'Clear Selection',
                    onPressed: () => prov.clearSelection(),
                  ),
                ],
              ),
            ),

          // Main View Content Area
          Expanded(
            child: _buildCurrentView(context, prov, groups),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add / Generate'),
        onPressed: () {
          _showCreateOrGenerateSheet(context, prov, activity);
        },
      ),
    );
  }

  Widget _viewChip(
      String label, GroupViewMode mode, IconData icon, GroupsProvider prov) {
    final isSelected = prov.viewMode == mode;
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : null),
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => prov.setViewMode(mode),
    );
  }

  Widget _buildCurrentView(
      BuildContext context, GroupsProvider prov, List<GroupModel> groups) {
    switch (prov.viewMode) {
      case GroupViewMode.spreadsheet:
        return Padding(
          padding: const EdgeInsets.all(16),
          child: SpreadsheetView(
            groups: groups,
            customColumns: prov.customColumns,
            columnValues: prov.columnValues,
            onUpdateTitle: (gId, title) {
              final g = prov.groups.firstWhere((x) => x.id == gId);
              prov.updateGroupDetails(g.copyWith(projectTitle: title));
            },
            onUpdateStatus: (gId, st) {
              final g = prov.groups.firstWhere((x) => x.id == gId);
              prov.updateGroupDetails(g.copyWith(status: st));
            },
            onUpdateCustomValue: (cId, gId, val) {
              prov.setColumnValue(columnId: cId, groupId: gId, value: val);
            },
            onOpenGroup: _openGroup,
          ),
        );

      case GroupViewMode.kanban:
        return KanbanView(
          groups: groups,
          onUpdateStatus: (gId, st) {
            final g = prov.groups.firstWhere((x) => x.id == gId);
            prov.updateGroupDetails(g.copyWith(status: st));
          },
          onOpenGroup: _openGroup,
        );

      case GroupViewMode.students:
        return StudentAllocationView(
          students: prov.allStudents,
          groups: prov.groups,
          onAssignStudent: (sId, gId) {
            prov.addStudentsToGroup(gId, [sId]);
          },
          onRemoveStudent: (gId, sId) {
            prov.removeStudentFromGroup(gId, sId);
          },
        );

      case GroupViewMode.compact:
        return CompactGroupsView(
          groups: groups,
          onOpenGroup: _openGroup,
        );

      case GroupViewMode.groups:
      default:
        if (groups.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.group_work_outlined, size: 54, color: Colors.grey),
                const SizedBox(height: 12),
                const Text('No groups created yet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text('Tap below to manually add a team or generate groups automatically',
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.bolt),
                  label: const Text('Open Group Engine'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GroupGeneratorScreen(activity: prov.currentActivity!),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 80),
          itemCount: groups.length,
          itemBuilder: (ctx, idx) {
            final g = groups[idx];
            return GroupCard(
              group: g,
              isSelected: prov.selectedGroupIds.contains(g.id),
              onToggleSelect: () => prov.toggleSelectGroup(g.id),
              onTap: () => _openGroup(g),
              onStatusChange: (newSt) {
                prov.updateGroupDetails(g.copyWith(status: newSt));
              },
              onRemoveMember: (sId) => prov.removeStudentFromGroup(g.id, sId),
              onSetLeader: (sId) => prov.setLeader(g.id, sId),
              onAddMember: () => _openGroup(g),
              onDelete: () => prov.deleteGroup(g.id),
              onEdit: () => _openGroup(g),
            );
          },
        );
    }
  }

  void _showCreateOrGenerateSheet(
      BuildContext context, GroupsProvider prov, ActivityModel activity) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add or Generate Groups',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bolt, color: AppColors.primary),
              ),
              title: const Text('Smart Group Generator Engine',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Auto-random, sequential, balanced snake-draft, or copy from past activities'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupGeneratorScreen(activity: activity),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: AppColors.success),
              ),
              title: const Text('Create Single Group Manually',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Add a single group with custom name and members'),
              onTap: () {
                Navigator.pop(ctx);
                _showCreateSingleGroupDialog(context, prov);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateSingleGroupDialog(BuildContext context, GroupsProvider prov) {
    final controller = TextEditingController(
      text: 'Group ${(prov.groups.length + 1).toString().padLeft(2, "0")}',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create New Group'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Group Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                prov.createGroup(name: name);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
