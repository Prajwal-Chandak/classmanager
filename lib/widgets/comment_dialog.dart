import 'package:flutter/material.dart';
import '../models/student.dart';
import '../models/task_model.dart';
import '../theme/app_colors.dart';

class CommentDialog extends StatefulWidget {
  final Student student;
  final String currentComment;
  final ValueChanged<String> onSave;

  const CommentDialog({
    Key? key,
    required this.student,
    required this.currentComment,
    required this.onSave,
  }) : super(key: key);

  static Future<void> show({
    required BuildContext context,
    required Student student,
    required String currentComment,
    required ValueChanged<String> onSave,
  }) {
    return showDialog(
      context: context,
      builder: (context) => CommentDialog(
        student: student,
        currentComment: currentComment,
        onSave: onSave,
      ),
    );
  }

  @override
  State<CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<CommentDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentComment);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.student.name,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.student.usn,
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Presets:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: TaskModel.quickComments.map((preset) {
                final isSelected = _controller.text == preset;
                return ChoiceChip(
                  label: Text(preset),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _controller.text = selected ? preset : '';
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              maxLines: 3,
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Enter comment / exception...',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (widget.currentComment.isNotEmpty || _controller.text.isNotEmpty)
          TextButton(
            onPressed: () {
              widget.onSave('');
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
            ),
            child: const Text('Clear'),
          ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(_controller.text.trim());
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
