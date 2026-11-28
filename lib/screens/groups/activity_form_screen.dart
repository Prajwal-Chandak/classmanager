import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';

class ActivityFormScreen extends StatefulWidget {
  final ActivityModel? existingActivity;
  final Function(ActivityModel activity, List<String>? defaultMilestones) onSave;

  const ActivityFormScreen({
    Key? key,
    this.existingActivity,
    required this.onSave,
  }) : super(key: key);

  @override
  State<ActivityFormScreen> createState() => _ActivityFormScreenState();
}

class _ActivityFormScreenState extends State<ActivityFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _subjectNameController;
  late TextEditingController _subjectCodeController;
  late TextEditingController _descriptionController;
  late TextEditingController _facultyCoordinatorController;
  late TextEditingController _deadlineController;
  late TextEditingController _preferredSizeController;
  late TextEditingController _maxSizeController;
  late String _category;
  late String _semester;
  late String _section;
  late String _colorHex;
  List<String>? _selectedMilestones;

  @override
  void initState() {
    super.initState();
    final a = widget.existingActivity;
    _nameController = TextEditingController(text: a?.name ?? '');
    _subjectNameController = TextEditingController(text: a?.subjectName ?? '');
    _subjectCodeController = TextEditingController(text: a?.subjectCode ?? '');
    _descriptionController = TextEditingController(text: a?.description ?? '');
    _facultyCoordinatorController =
        TextEditingController(text: a?.facultyCoordinator ?? '');
    _deadlineController = TextEditingController(text: a?.deadline ?? '');
    _preferredSizeController =
        TextEditingController(text: '${a?.preferredGroupSize ?? 4}');
    _maxSizeController = TextEditingController(text: '${a?.maxGroupSize ?? 5}');
    _category = a?.category ?? 'Mini Project';
    _semester = a?.semester ?? 'III';
    _section = a?.section ?? 'D';
    _colorHex = a?.colorHex ?? '#4F46E5';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subjectNameController.dispose();
    _subjectCodeController.dispose();
    _descriptionController.dispose();
    _facultyCoordinatorController.dispose();
    _deadlineController.dispose();
    _preferredSizeController.dispose();
    _maxSizeController.dispose();
    super.dispose();
  }

  void _applyTemplate(ActivityTemplate template) {
    setState(() {
      _nameController.text = template.name;
      _category = template.category;
      _descriptionController.text = template.description;
      _preferredSizeController.text = '${template.defaultPreferredSize}';
      _maxSizeController.text = '${template.defaultMaxSize}';
      _colorHex = template.colorHex;
      _selectedMilestones = template.defaultMilestones;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingActivity != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Activity' : 'Create Activity'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Built-in Templates Carousel
          if (!isEditing) ...[
            const Text(
              'Select a Template (or customize below):',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ActivityModel.templates.map((tpl) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: CircleAvatar(
                        radius: 8,
                        backgroundColor: Color(
                            int.parse(tpl.colorHex.replaceFirst('#', '0xFF'))),
                      ),
                      label: Text(tpl.name),
                      onPressed: () => _applyTemplate(tpl),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
          ],

          // Compulsory: Activity Name
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Activity Name *',
              hintText: 'e.g. Design & Analysis of Algorithms Mini-Project',
            ),
          ),
          const SizedBox(height: 14),

          // Subject Name & Code
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _subjectNameController,
                  decoration: const InputDecoration(
                    labelText: 'Subject Name (Optional)',
                    hintText: 'e.g. DAA, OS, DBMS',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _subjectCodeController,
                  decoration: const InputDecoration(
                    labelText: 'Code',
                    hintText: 'e.g. 21CS32',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Category & Faculty Coordinator
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _facultyCoordinatorController,
                  decoration: const InputDecoration(
                    labelText: 'Faculty Coordinator (Optional)',
                    hintText: 'e.g. Dr. John / Prof. Smith',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    'Mini Project',
                    'Major Project',
                    'Community Project',
                    'Lab Groups',
                    'Seminar',
                    'Presentation',
                    'Assignment',
                    'Hackathon',
                    'Competition',
                    'Classroom Activity',
                    'Industrial Visit',
                    'Custom Activity',
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Group Size Configuration
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _preferredSizeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Group Size',
                    hintText: '4',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _maxSizeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Maximum Size',
                    hintText: '5',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Deadline Picker
          TextField(
            controller: _deadlineController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Submission Deadline (Optional)',
              hintText: 'YYYY-MM-DD',
              suffixIcon: Icon(Icons.calendar_today, size: 18),
            ),
            onTap: () async {
              DateTime initial = DateTime.now().add(const Duration(days: 30));
              try {
                if (_deadlineController.text.isNotEmpty) {
                  initial = DateTime.parse(_deadlineController.text);
                }
              } catch (_) {}

              final picked = await showDatePicker(
                context: context,
                initialDate: initial,
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now().add(const Duration(days: 730)),
              );
              if (picked != null) {
                setState(() {
                  _deadlineController.text =
                      DateFormat('yyyy-MM-dd').format(picked);
                });
              }
            },
          ),
          const SizedBox(height: 14),

          // Description
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Activity Description & Guidelines (Optional)',
              hintText: 'Enter guidelines, deliverables, rubric details...',
            ),
          ),
          const SizedBox(height: 24),

          // Save Button
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: AppColors.primary,
            ),
            onPressed: () {
              final name = _nameController.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter an activity name')),
                );
                return;
              }

              final preferredSize =
                  int.tryParse(_preferredSizeController.text.trim()) ?? 4;
              final maxSize = int.tryParse(_maxSizeController.text.trim()) ?? 5;
              final now = DateTime.now();
              final dateStr = DateFormat('yyyy-MM-dd').format(now);

              final activity = ActivityModel(
                id: widget.existingActivity?.id ?? 0,
                name: name,
                subjectName: _subjectNameController.text.trim(),
                subjectCode: _subjectCodeController.text.trim(),
                category: _category,
                description: _descriptionController.text.trim(),
                facultyCoordinator: _facultyCoordinatorController.text.trim(),
                createdDate: widget.existingActivity?.createdDate ?? dateStr,
                deadline: _deadlineController.text.trim(),
                semester: _semester,
                section: _section,
                preferredGroupSize: preferredSize,
                maxGroupSize: maxSize,
                colorHex: _colorHex,
                isArchived: widget.existingActivity?.isArchived ?? false,
                isPinned: widget.existingActivity?.isPinned ?? false,
                isLocked: widget.existingActivity?.isLocked ?? false,
                createdAt: widget.existingActivity?.createdAt ??
                    now.toIso8601String(),
                updatedAt: now.toIso8601String(),
              );

              widget.onSave(activity, _selectedMilestones);
              Navigator.pop(context);
            },
            child: Text(isEditing ? 'Save Changes' : 'Create Activity'),
          ),
        ],
      ),
    );
  }
}
