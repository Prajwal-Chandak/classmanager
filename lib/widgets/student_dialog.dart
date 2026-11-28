import 'package:flutter/material.dart';
import '../models/student.dart';
import '../theme/app_colors.dart';

class StudentDialog extends StatefulWidget {
  final Student? existingStudent;
  final Function(String name, String usn) onSave;
  final VoidCallback? onDelete;

  const StudentDialog({
    Key? key,
    this.existingStudent,
    required this.onSave,
    this.onDelete,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    Student? existingStudent,
    required Function(String name, String usn) onSave,
    VoidCallback? onDelete,
  }) {
    return showDialog(
      context: context,
      builder: (context) => StudentDialog(
        existingStudent: existingStudent,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<StudentDialog> createState() => _StudentDialogState();
}

class _StudentDialogState extends State<StudentDialog> {
  late TextEditingController _nameController;
  late TextEditingController _usnController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingStudent?.name ?? '');
    _usnController =
        TextEditingController(text: widget.existingStudent?.usn ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingStudent != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Student' : 'Add Student',
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'e.g. PRAJWAL CHANDAK',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _usnController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'USN',
                hintText: 'e.g. 1NH25CS532-T',
              ),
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
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final usn = _usnController.text.trim();
            if (name.isEmpty || usn.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please enter both name and USN')),
              );
              return;
            }
            widget.onSave(name, usn);
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
