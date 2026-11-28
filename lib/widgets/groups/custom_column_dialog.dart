import 'package:flutter/material.dart';
import '../../models/custom_column_model.dart';
import '../../theme/app_colors.dart';

class CustomColumnDialog extends StatefulWidget {
  final int activityId;
  final CustomColumnModel? existingColumn;
  final ValueChanged<CustomColumnModel> onSave;
  final VoidCallback? onDelete;

  const CustomColumnDialog({
    Key? key,
    required this.activityId,
    this.existingColumn,
    required this.onSave,
    this.onDelete,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required int activityId,
    CustomColumnModel? existingColumn,
    required ValueChanged<CustomColumnModel> onSave,
    VoidCallback? onDelete,
  }) {
    return showDialog(
      context: context,
      builder: (context) => CustomColumnDialog(
        activityId: activityId,
        existingColumn: existingColumn,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<CustomColumnDialog> createState() => _CustomColumnDialogState();
}

class _CustomColumnDialogState extends State<CustomColumnDialog> {
  late TextEditingController _nameController;
  late TextEditingController _defaultValueController;
  late TextEditingController _optionsController;
  late String _dataType;
  late String _scope;
  late bool _isRequired;
  late bool _isVisible;
  late bool _includeInPdf;

  @override
  void initState() {
    super.initState();
    final col = widget.existingColumn;
    _nameController = TextEditingController(text: col?.name ?? '');
    _defaultValueController = TextEditingController(text: col?.defaultValue ?? '');
    _optionsController = TextEditingController(text: col?.options.join(', ') ?? 'Approved, Pending, Rejected');
    _dataType = col?.dataType ?? 'text';
    _scope = col?.scope ?? 'group';
    _isRequired = col?.isRequired ?? false;
    _isVisible = col?.isVisible ?? true;
    _includeInPdf = col?.includeInPdf ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _defaultValueController.dispose();
    _optionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingColumn != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Custom Column' : 'Add Custom Column',
          style: const TextStyle(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick suggestions chips
            if (!isEditing) ...[
              const Text('Preset Suggestions:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: CustomColumnModel.presetColumnNames.take(6).map((preset) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(preset, style: const TextStyle(fontSize: 11)),
                        onPressed: () {
                          setState(() {
                            _nameController.text = preset;
                            if (preset.contains('Marks')) _dataType = 'marks';
                            if (preset.contains('Link') || preset.contains('Repository')) _dataType = 'url';
                            if (preset.contains('Date')) _dataType = 'date';
                            if (preset.contains('Approval') || preset.contains('Submitted')) _dataType = 'checkbox';
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Column Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Column Name',
                hintText: 'e.g. Project Title, Review 1 Marks',
              ),
            ),
            const SizedBox(height: 12),

            // Data Type
            DropdownButtonFormField<String>(
              value: _dataType,
              decoration: const InputDecoration(labelText: 'Data Type'),
              items: const [
                DropdownMenuItem(value: 'text', child: Text('Short Text')),
                DropdownMenuItem(value: 'long_text', child: Text('Long Text / Notes')),
                DropdownMenuItem(value: 'number', child: Text('Whole Number')),
                DropdownMenuItem(value: 'decimal', child: Text('Decimal Number')),
                DropdownMenuItem(value: 'marks', child: Text('Marks / Score')),
                DropdownMenuItem(value: 'percentage', child: Text('Percentage (%)')),
                DropdownMenuItem(value: 'date', child: Text('Date Picker')),
                DropdownMenuItem(value: 'checkbox', child: Text('Checkbox (Yes/No)')),
                DropdownMenuItem(value: 'dropdown', child: Text('Dropdown Selection')),
                DropdownMenuItem(value: 'rating', child: Text('Rating (1 to 5 Stars)')),
                DropdownMenuItem(value: 'url', child: Text('URL / Link')),
                DropdownMenuItem(value: 'faculty', child: Text('Faculty Name')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _dataType = val);
              },
            ),
            const SizedBox(height: 12),

            // Scope (Group-level vs Student-level)
            DropdownButtonFormField<String>(
              value: _scope,
              decoration: const InputDecoration(labelText: 'Scope'),
              items: const [
                DropdownMenuItem(value: 'group', child: Text('Group-Level (1 value per group)')),
                DropdownMenuItem(value: 'student', child: Text('Student-Level (Per team member)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _scope = val);
              },
            ),
            const SizedBox(height: 12),

            // Dropdown Options (if dropdown selected)
            if (_dataType == 'dropdown') ...[
              TextField(
                controller: _optionsController,
                decoration: const InputDecoration(
                  labelText: 'Dropdown Options (comma separated)',
                  hintText: 'e.g. Approved, Pending, Rejected',
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Default Value
            TextField(
              controller: _defaultValueController,
              decoration: const InputDecoration(
                labelText: 'Default Value (Optional)',
                hintText: 'e.g. Pending, 0',
              ),
            ),
            const SizedBox(height: 10),

            // Toggles
            CheckboxListTile(
              title: const Text('Include in PDF Export', style: TextStyle(fontSize: 13.5)),
              value: _includeInPdf,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) => setState(() => _includeInPdf = val ?? true),
            ),
            CheckboxListTile(
              title: const Text('Visible in Spreadsheets', style: TextStyle(fontSize: 13.5)),
              value: _isVisible,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (val) => setState(() => _isVisible = val ?? true),
            ),
          ],
        ),
      ),
      actions: [
        if (isEditing && widget.onDelete != null)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a column name')),
              );
              return;
            }

            final options = _optionsController.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList();

            final col = CustomColumnModel(
              id: widget.existingColumn?.id ?? 0,
              activityId: widget.activityId,
              name: name,
              dataType: _dataType,
              scope: _scope,
              defaultValue: _defaultValueController.text.trim(),
              isRequired: _isRequired,
              options: options,
              isVisible: _isVisible,
              includeInPdf: _includeInPdf,
            );

            widget.onSave(col);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
