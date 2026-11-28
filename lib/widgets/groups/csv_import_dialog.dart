import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/student.dart';
import '../../services/csv_service.dart';
import '../../theme/app_colors.dart';

class CsvImportDialog extends StatefulWidget {
  final List<Student> students;
  final Function(Map<String, List<String>> groupToUsns) onConfirmImport;

  const CsvImportDialog({
    Key? key,
    required this.students,
    required this.onConfirmImport,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required List<Student> students,
    required Function(Map<String, List<String>> groupToUsns) onConfirmImport,
  }) {
    return showDialog(
      context: context,
      builder: (context) => CsvImportDialog(
        students: students,
        onConfirmImport: onConfirmImport,
      ),
    );
  }

  @override
  State<CsvImportDialog> createState() => _CsvImportDialogState();
}

class _CsvImportDialogState extends State<CsvImportDialog> {
  CsvImportResult? _importResult;
  bool _isLoading = false;

  Future<void> _pickFile() async {
    setState(() => _isLoading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        final parsed = CsvService.parseImportCsv(
          csvContent: content,
          existingStudents: widget.students,
        );
        setState(() => _importResult = parsed);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error reading CSV: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _shareTemplate() async {
    try {
      final template = CsvService.generateImportTemplateCsv();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/group_import_template.csv');
      await file.writeAsString(template);

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv', name: 'group_import_template.csv')],
        subject: 'Class Tracker - Group Import Template',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing template: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import Groups from CSV',
          style: TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Upload a spreadsheet (CSV) containing "Group Name" and student "USN" columns.',
                style: TextStyle(fontSize: 12.5),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                icon: const Icon(Icons.file_download_outlined, size: 16),
                label: const Text('Download CSV Import Template'),
                onPressed: _shareTemplate,
              ),

              const SizedBox(height: 14),

              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Choose CSV File from Device'),
                  onPressed: _isLoading ? null : _pickFile,
                ),
              ),

              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                ),

              if (_importResult != null) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),

                Text(
                  'Import Summary:',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                Text('• Groups detected: ${_importResult!.groupToUsns.length}'),
                Text(
                    '• Total student allocations: ${_importResult!.groupToUsns.values.fold(0, (a, b) => a + b.length)}'),

                if (_importResult!.unknownUsns.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '⚠️ Unknown USNs (${_importResult!.unknownUsns.length}):',
                          style: const TextStyle(
                              color: AppColors.danger, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        Text(
                          _importResult!.unknownUsns.join(', '),
                          style: const TextStyle(fontSize: 11, color: AppColors.danger),
                        ),
                      ],
                    ),
                  ),
                ],

                if (_importResult!.duplicateUsns.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Note: ${_importResult!.duplicateUsns.length} duplicate USN entries were ignored.',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.warning),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        if (_importResult != null && _importResult!.groupToUsns.isNotEmpty)
          ElevatedButton(
            onPressed: () {
              widget.onConfirmImport(_importResult!.groupToUsns);
              Navigator.pop(context);
            },
            child: const Text('Confirm & Create Groups'),
          ),
      ],
    );
  }
}
