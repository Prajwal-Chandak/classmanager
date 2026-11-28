import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/groups_provider.dart';
import '../../providers/class_tracker_provider.dart';
import '../../services/groups_pdf_service.dart';
import '../../services/print_share_service.dart';
import '../../theme/app_colors.dart';

class GroupsPdfSheet extends StatefulWidget {
  const GroupsPdfSheet({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const GroupsPdfSheet(),
    );
  }

  @override
  State<GroupsPdfSheet> createState() => _GroupsPdfSheetState();
}

class _GroupsPdfSheetState extends State<GroupsPdfSheet> {
  GroupsPdfFormat _format = GroupsPdfFormat.groupList;
  bool _isLandscape = false;
  bool _includeUsn = true;
  bool _printFriendlyBw = false;
  bool _isGenerating = false;

  Future<Uint8List> _generatePdf(
      GroupsProvider groupsProv, ClassTrackerProvider classProv) async {
    return await GroupsPdfService.generateGroupsPdf(
      classInfo: classProv.classInfo,
      activity: groupsProv.currentActivity!,
      allGroups: groupsProv.groups,
      allStudents: groupsProv.allStudents,
      customColumns: groupsProv.customColumns,
      columnValues: groupsProv.columnValues,
      criteria: groupsProv.criteria,
      scores: groupsProv.scores,
      options: GroupsPdfOptions(
        format: _format,
        isLandscape: _isLandscape,
        includeUsn: _includeUsn,
        printFriendlyBw: _printFriendlyBw,
        selectedGroupIds: groupsProv.selectedGroupIds.toList(),
      ),
    );
  }

  String _getFileName(GroupsProvider groupsProv) {
    final actName = groupsProv.currentActivity?.name.replaceAll(RegExp(r'\W+'), '_') ?? 'Activity';
    return 'Class_III-D_${actName}_Groups.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final groupsProv = context.watch<GroupsProvider>();
    final classProv = context.watch<ClassTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (groupsProv.currentActivity == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Export Groups & Projects PDF',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Format selector
          DropdownButtonFormField<GroupsPdfFormat>(
            value: _format,
            decoration: const InputDecoration(labelText: 'Report Format'),
            items: const [
              DropdownMenuItem(
                value: GroupsPdfFormat.groupList,
                child: Text('Complete Group List with Members'),
              ),
              DropdownMenuItem(
                value: GroupsPdfFormat.studentAllocation,
                child: Text('Student-Wise Allocation Roster'),
              ),
              DropdownMenuItem(
                value: GroupsPdfFormat.evaluationMarks,
                child: Text('Marks & Evaluation Report'),
              ),
              DropdownMenuItem(
                value: GroupsPdfFormat.unassignedOnly,
                child: Text('Unassigned Students List'),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _format = val;
                  if (val == GroupsPdfFormat.evaluationMarks) {
                    _isLandscape = true;
                  }
                });
              }
            },
          ),
          const SizedBox(height: 12),

          // Toggles row
          SwitchListTile(
            title: const Text('Landscape Orientation', style: TextStyle(fontSize: 13.5)),
            value: _isLandscape,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _isLandscape = val),
          ),
          SwitchListTile(
            title: const Text('Include Student USNs', style: TextStyle(fontSize: 13.5)),
            value: _includeUsn,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _includeUsn = val),
          ),
          SwitchListTile(
            title: const Text('Black & White Print Friendly Mode', style: TextStyle(fontSize: 13.5)),
            value: _printFriendlyBw,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _printFriendlyBw = val),
          ),

          if (groupsProv.selectedGroupIds.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(
                'Note: Exporting ${groupsProv.selectedGroupIds.length} selected group(s).',
                style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ),

          const SizedBox(height: 16),

          // Buttons
          if (_isGenerating)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.print, size: 18),
                    label: const Text('Print'),
                    onPressed: () async {
                      setState(() => _isGenerating = true);
                      try {
                        final pdfBytes = await _generatePdf(groupsProv, classProv);
                        await PrintShareService.printPdf(
                            pdfBytes, _getFileName(groupsProv));
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Print error: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _isGenerating = false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F9D58),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.file_download, size: 18),
                    label: const Text('Save PDF'),
                    onPressed: () async {
                      setState(() => _isGenerating = true);
                      try {
                        final pdfBytes = await _generatePdf(groupsProv, classProv);
                        final path = await PrintShareService.savePdfToDevice(
                            pdfBytes, _getFileName(groupsProv));
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Saved to $path')),
                          );
                          Navigator.pop(context);
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Save error: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _isGenerating = false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25A244),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Share'),
                    onPressed: () async {
                      setState(() => _isGenerating = true);
                      try {
                        final pdfBytes = await _generatePdf(groupsProv, classProv);
                        await PrintShareService.sharePdf(
                          pdfBytes: pdfBytes,
                          fileName: _getFileName(groupsProv),
                          textSummary: '${classProv.classInfo.className} - ${groupsProv.currentActivity?.name} Group Allocations',
                        );
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Share error: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _isGenerating = false);
                      }
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
