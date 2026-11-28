import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';

class TaskDialog extends StatefulWidget {
  final TaskModel? existingTask;
  final bool canDelete;
  final ValueChanged<TaskModel> onSave;
  final VoidCallback? onDelete;

  const TaskDialog({
    Key? key,
    this.existingTask,
    this.canDelete = true,
    required this.onSave,
    this.onDelete,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    TaskModel? existingTask,
    bool canDelete = true,
    required ValueChanged<TaskModel> onSave,
    VoidCallback? onDelete,
  }) {
    return showDialog(
      context: context,
      builder: (context) => TaskDialog(
        existingTask: existingTask,
        canDelete: canDelete,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  late TextEditingController _nameController;
  late TextEditingController _dateController;
  late TextEditingController _optionsController;
  late String _type;
  late int _defaultIndex;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTask;
    final now = DateTime.now();
    final defaultDate = DateFormat('yyyy-MM-dd').format(now);

    _nameController = TextEditingController(text: t?.name ?? '');
    _dateController = TextEditingController(text: t?.date ?? defaultDate);
    _type = t?.type ?? 'check';
    _optionsController = TextEditingController(
      text: t != null ? t.options.join(', ') : 'Present, Absent',
    );
    _defaultIndex = t?.defaultIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _optionsController.dispose();
    super.dispose();
  }

  List<String> _getParsedOptions() {
    final opts = _optionsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (_type == 'check') {
      return opts.take(2).toList();
    }
    return opts;
  }

  void _applyPreset(TaskPreset preset) {
    setState(() {
      _nameController.text = preset.name;
      _type = preset.type;
      _optionsController.text = preset.options.join(', ');
      _defaultIndex = preset.defaultIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;
    final options = _getParsedOptions();

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Task' : 'Create New Task',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Task Name',
                hintText: 'e.g. Lab Record Submission',
              ),
            ),
            const SizedBox(height: 12),
            // Date Picker Field
            TextField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Date',
                suffixIcon: Icon(Icons.calendar_today, size: 18),
              ),
              onTap: () async {
                DateTime initial = DateTime.now();
                try {
                  initial = DateTime.parse(_dateController.text);
                } catch (_) {}
                final picked = await showDatePicker(
                  context: context,
                  initialDate: initial,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() {
                    _dateController.text =
                        DateFormat('yyyy-MM-dd').format(picked);
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            // Quick Presets
            const Text(
              'Quick Presets:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: TaskModel.presets.map((preset) {
                return ActionChip(
                  label: Text(preset.name, style: const TextStyle(fontSize: 11.5)),
                  onPressed: () => _applyPreset(preset),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            // Input Type Dropdown
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Input Type'),
              items: const [
                DropdownMenuItem(
                  value: 'check',
                  child: Text('Checkbox (2 states)'),
                ),
                DropdownMenuItem(
                  value: 'select',
                  child: Text('Dropdown (multiple options)'),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _type = val;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            // Options editor
            TextField(
              controller: _optionsController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _type == 'check'
                    ? 'Two States (checked, unchecked)'
                    : 'Options (comma separated)',
                hintText: _type == 'check'
                    ? 'Present, Absent'
                    : 'Submitted, Late, Not submitted',
              ),
            ),
            const SizedBox(height: 12),
            // Default Status Dropdown
            DropdownButtonFormField<int>(
              value: (_defaultIndex >= 0 && _defaultIndex < options.length)
                  ? _defaultIndex
                  : 0,
              decoration: const InputDecoration(labelText: 'Everyone Starts As'),
              items: [
                for (int i = 0; i < options.length; i++)
                  DropdownMenuItem<int>(
                    value: i,
                    child: Text(options[i]),
                  ),
              ],
              onChanged: (idx) {
                if (idx != null) {
                  setState(() {
                    _defaultIndex = idx;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        if (isEditing && widget.canDelete)
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final opts = _getParsedOptions();

            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter a task name')),
              );
              return;
            }
            if (opts.length < 2) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please provide at least 2 options')),
              );
              return;
            }

            final task = TaskModel(
              id: widget.existingTask?.id ?? 0,
              name: name,
              date: _dateController.text,
              type: _type,
              options: opts,
              defaultIndex: (_defaultIndex >= 0 && _defaultIndex < opts.length)
                  ? _defaultIndex
                  : 0,
            );

            widget.onSave(task);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
