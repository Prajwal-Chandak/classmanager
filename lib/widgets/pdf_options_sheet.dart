import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/class_tracker_provider.dart';
import '../services/pdf_service.dart';
import '../services/print_share_service.dart';
import '../theme/app_colors.dart';

class PdfOptionsSheet extends StatefulWidget {
  const PdfOptionsSheet({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const PdfOptionsSheet(),
    );
  }

  @override
  State<PdfOptionsSheet> createState() => _PdfOptionsSheetState();
}

class _PdfOptionsSheetState extends State<PdfOptionsSheet> {
  bool _allTasks = false;
  bool _pendingOnly = false;
  bool _singlePageTwoHalves = true;
  bool _isGenerating = false;

  Future<Uint8List> _generatePdf(ClassTrackerProvider provider) async {
    return await PdfService.generateReportPdf(
      classInfo: provider.classInfo,
      students: provider.allStudents,
      tasks: provider.allTasks,
      currentTask: provider.currentTask!,
      allRecords: provider.allRecords,
      options: PdfExportOptions(
        allTasks: _allTasks,
        pendingOnly: _pendingOnly,
        singlePageTwoHalves: _singlePageTwoHalves,
      ),
    );
  }

  String _getFileName(ClassTrackerProvider provider) {
    final taskName = _allTasks ? 'All_Tasks' : provider.currentTask?.name ?? 'Task';
    final clean = taskName.replaceAll(RegExp(r'\W+'), '_');
    return 'Class_III-D_$clean.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClassTrackerProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (provider.currentTask == null) {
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
              const Text(
                'Export & Print Options',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Scope Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<bool>(
                isExpanded: true,
                value: _allTasks,
                items: [
                  DropdownMenuItem(
                    value: false,
                    child: Text('This Task: ${provider.currentTask!.name}'),
                  ),
                  const DropdownMenuItem(
                    value: true,
                    child: Text('All Tasks (Consolidated Table)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _allTasks = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Checkboxes
          CheckboxListTile(
            title: const Text('Pending students only', style: TextStyle(fontSize: 14)),
            subtitle: const Text('Exclude students who have completed this task',
                style: TextStyle(fontSize: 12)),
            value: _pendingOnly,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (val) => setState(() => _pendingOnly = val ?? false),
          ),
          if (!_allTasks)
            CheckboxListTile(
              title: const Text('1 Page (2 Halves / 2 Columns)', style: TextStyle(fontSize: 14)),
              subtitle: const Text('Splits 62 students across 2 columns to fit neatly on 1 page',
                  style: TextStyle(fontSize: 12)),
              value: _singlePageTwoHalves,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) => setState(() => _singlePageTwoHalves = val ?? true),
            ),

          const SizedBox(height: 20),

          // 3 Big Action Buttons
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
                // Print Button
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
                        final pdfBytes = await _generatePdf(provider);
                        await PrintShareService.printPdf(
                            pdfBytes, _getFileName(provider));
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

                // Download Button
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
                        final pdfBytes = await _generatePdf(provider);
                        final savedPath = await PrintShareService.savePdfToDevice(
                            pdfBytes, _getFileName(provider));
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Saved to $savedPath')),
                          );
                          Navigator.pop(context);
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Download error: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _isGenerating = false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Share Button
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
                        final pdfBytes = await _generatePdf(provider);
                        final summary = PrintShareService.generateWhatsAppSummary(
                          classInfo: provider.classInfo,
                          students: provider.allStudents,
                          targetTasks: _allTasks
                              ? provider.allTasks
                              : [provider.currentTask!],
                          allRecords: provider.allRecords,
                        );
                        await PrintShareService.sharePdf(
                          pdfBytes: pdfBytes,
                          fileName: _getFileName(provider),
                          textSummary: summary,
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
