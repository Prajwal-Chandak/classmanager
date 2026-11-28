import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/groups_provider.dart';
import '../../models/student.dart';
import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';

class GroupGeneratorScreen extends StatefulWidget {
  final ActivityModel activity;

  const GroupGeneratorScreen({
    Key? key,
    required this.activity,
  }) : super(key: key);

  @override
  State<GroupGeneratorScreen> createState() => _GroupGeneratorScreenState();
}

class _GroupGeneratorScreenState extends State<GroupGeneratorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Manual tab state
  final Set<int> _manualSelectedStudentIds = {};
  int? _manualSelectedLeaderId;
  final TextEditingController _manualGroupNameCtrl = TextEditingController();

  // Random tab state
  final TextEditingController _numGroupsCtrl = TextEditingController();
  final TextEditingController _studentsPerGroupCtrl = TextEditingController();
  final TextEditingController _groupPrefixCtrl =
      TextEditingController(text: 'Group ');
  bool _preserveExisting = false;
  final Set<int> _excludedStudentIds = {};

  // Sequential tab state
  SequentialOrderType _seqOrderType = SequentialOrderType.usn;
  final TextEditingController _seqStudentsPerGroupCtrl =
      TextEditingController(text: '4');

  // Balanced tab state
  final Map<int, TextEditingController> _scoreControllers = {};

  // Reuse tab state
  int? _selectedSourceActivityId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _manualGroupNameCtrl.text = 'Group 01';
    _numGroupsCtrl.text = '${(62 / widget.activity.preferredGroupSize).ceil()}';
    _studentsPerGroupCtrl.text = '${widget.activity.preferredGroupSize}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _manualGroupNameCtrl.dispose();
    _numGroupsCtrl.dispose();
    _studentsPerGroupCtrl.dispose();
    _groupPrefixCtrl.dispose();
    _seqStudentsPerGroupCtrl.dispose();
    for (final c in _scoreControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupsProv = context.watch<GroupsProvider>();
    final students = groupsProv.allStudents;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Creation Engine'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Manual'),
            Tab(text: 'Random'),
            Tab(text: 'Sequential'),
            Tab(text: 'Balanced'),
            Tab(text: 'Reuse'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 1. Manual Grouping Tab
          _buildManualTab(context, groupsProv, students, isDark),

          // 2. Automatic Random Grouping Tab
          _buildRandomTab(context, groupsProv, students, isDark),

          // 3. Sequential Grouping Tab
          _buildSequentialTab(context, groupsProv, students, isDark),

          // 4. Balanced Grouping Tab
          _buildBalancedTab(context, groupsProv, students, isDark),

          // 5. Group Reuse Tab
          _buildReuseTab(context, groupsProv, isDark),
        ],
      ),
    );
  }

  // --- 1. Manual Tab ---
  Widget _buildManualTab(BuildContext context, GroupsProvider prov,
      List<Student> students, bool isDark) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _manualGroupNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Group Name',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: const Icon(Icons.group_add, size: 18),
                label: Text('Create (${_manualSelectedStudentIds.length})'),
                onPressed: _manualSelectedStudentIds.isEmpty
                    ? null
                    : () async {
                        final gName = _manualGroupNameCtrl.text.trim();
                        await prov.createGroup(
                          name: gName,
                          studentIds: _manualSelectedStudentIds.toList(),
                          leaderId: _manualSelectedLeaderId,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Created $gName successfully!')),
                          );
                          Navigator.pop(context);
                        }
                      },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Students (Leader marked with ★):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_manualSelectedStudentIds.length == students.length) {
                      _manualSelectedStudentIds.clear();
                      _manualSelectedLeaderId = null;
                    } else {
                      _manualSelectedStudentIds
                          .addAll(students.map((s) => s.id));
                    }
                  });
                },
                child: Text(_manualSelectedStudentIds.length == students.length
                    ? 'Deselect All'
                    : 'Select All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: students.length,
            itemBuilder: (ctx, idx) {
              final s = students[idx];
              final isSelected = _manualSelectedStudentIds.contains(s.id);
              final isLeader = _manualSelectedLeaderId == s.id;

              return CheckboxListTile(
                value: isSelected,
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: [
                    if (isLeader) ...[
                      const Icon(Icons.star, size: 16, color: Color(0xFFEAB308)),
                      const SizedBox(width: 4),
                    ],
                    Expanded(child: Text(s.name, style: const TextStyle(fontSize: 13.5))),
                  ],
                ),
                subtitle: Text(s.usn, style: const TextStyle(fontSize: 11.5)),
                secondary: isSelected
                    ? IconButton(
                        icon: Icon(
                          isLeader ? Icons.star : Icons.star_border,
                          color: isLeader ? const Color(0xFFEAB308) : Colors.grey,
                        ),
                        tooltip: 'Set as Leader',
                        onPressed: () {
                          setState(() {
                            _manualSelectedLeaderId = isLeader ? null : s.id;
                          });
                        },
                      )
                    : null,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _manualSelectedStudentIds.add(s.id);
                      if (_manualSelectedLeaderId == null) {
                        _manualSelectedLeaderId = s.id;
                      }
                    } else {
                      _manualSelectedStudentIds.remove(s.id);
                      if (_manualSelectedLeaderId == s.id) {
                        _manualSelectedLeaderId = null;
                      }
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // --- 2. Random Tab ---
  Widget _buildRandomTab(BuildContext context, GroupsProvider prov,
      List<Student> students, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Automatic Random Distribution',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        const Text(
          'Randomly distributes all students evenly into balanced teams.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _numGroupsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Number of Groups'),
                onChanged: (val) {
                  final n = int.tryParse(val);
                  if (n != null && n > 0) {
                    _studentsPerGroupCtrl.text = '${(students.length / n).ceil()}';
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _studentsPerGroupCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Students Per Group'),
                onChanged: (val) {
                  final s = int.tryParse(val);
                  if (s != null && s > 0) {
                    _numGroupsCtrl.text = '${(students.length / s).ceil()}';
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _groupPrefixCtrl,
          decoration: const InputDecoration(
            labelText: 'Group Name Prefix',
            hintText: 'e.g. Group , Team , Batch ',
          ),
        ),
        const SizedBox(height: 14),
        SwitchListTile(
          title: const Text('Preserve Existing Groups'),
          subtitle: const Text('Only distribute currently unassigned students'),
          value: _preserveExisting,
          contentPadding: EdgeInsets.zero,
          onChanged: (val) => setState(() => _preserveExisting = val),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.shuffle, size: 18),
          label: const Text('Generate Random Groups Now'),
          onPressed: () async {
            final numG = int.tryParse(_numGroupsCtrl.text.trim());
            final studentsPerG = int.tryParse(_studentsPerGroupCtrl.text.trim());
            final prefix = _groupPrefixCtrl.text.isNotEmpty
                ? _groupPrefixCtrl.text
                : 'Group ';

            await prov.generateRandomGroups(
              targetNumGroups: numG,
              targetStudentsPerGroup: studentsPerG,
              preserveExisting: _preserveExisting,
              groupPrefix: prefix,
            );

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Random groups generated successfully!')),
              );
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }

  // --- 3. Sequential Tab ---
  Widget _buildSequentialTab(BuildContext context, GroupsProvider prov,
      List<Student> students, bool isDark) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Sequential Roster Grouping',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text(
          'Partitions students sequentially based on their USN, alphabetical name or roll order.',
          style: TextStyle(fontSize: 12.5, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<SequentialOrderType>(
          value: _seqOrderType,
          decoration: const InputDecoration(labelText: 'Order Sequence'),
          items: const [
            DropdownMenuItem(
                value: SequentialOrderType.usn, child: Text('USN Order')),
            DropdownMenuItem(
                value: SequentialOrderType.alphabetical,
                child: Text('Alphabetical by Name')),
            DropdownMenuItem(
                value: SequentialOrderType.original,
                child: Text('Original Roster Order')),
            DropdownMenuItem(
                value: SequentialOrderType.reverse,
                child: Text('Reverse Roster Order')),
          ],
          onChanged: (val) {
            if (val != null) setState(() => _seqOrderType = val);
          },
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _seqStudentsPerGroupCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Students Per Group'),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: const Icon(Icons.format_list_numbered, size: 18),
          label: const Text('Generate Sequential Groups'),
          onPressed: () async {
            final sz = int.tryParse(_seqStudentsPerGroupCtrl.text.trim()) ?? 4;
            await prov.generateSequentialGroups(
              orderType: _seqOrderType,
              targetStudentsPerGroup: sz,
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sequential groups created!')),
              );
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }

  // --- 4. Balanced Tab ---
  Widget _buildBalancedTab(BuildContext context, GroupsProvider prov,
      List<Student> students, bool isDark) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Balanced Grouping (Snake Draft)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text(
                'Enter numerical scores/marks (e.g. 1 to 100 or CGPA) for students. The algorithm balances group average ratings evenly.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(44),
                ),
                icon: const Icon(Icons.balance, size: 18),
                label: const Text('Generate Balanced Groups'),
                onPressed: () async {
                  final scoreMap = <int, double>{};
                  for (final s in students) {
                    final val =
                        double.tryParse(_scoreControllers[s.id]?.text ?? '') ??
                            50.0;
                    scoreMap[s.id] = val;
                  }

                  await prov.generateBalancedGroups(studentScores: scoreMap);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Balanced groups generated!')),
                    );
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: students.length,
            itemBuilder: (ctx, idx) {
              final s = students[idx];
              _scoreControllers.putIfAbsent(
                  s.id, () => TextEditingController(text: '${50 + (idx % 40)}'));

              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.name, style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(s.usn, style: const TextStyle(fontSize: 11.5)),
                trailing: SizedBox(
                  width: 70,
                  child: TextField(
                    controller: _scoreControllers[s.id],
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      hintText: 'Score',
                      isDense: true,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- 5. Reuse Tab ---
  Widget _buildReuseTab(
      BuildContext context, GroupsProvider prov, bool isDark) {
    final otherActivities =
        prov.activities.where((a) => a.id != widget.activity.id).toList();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Copy Groups From Another Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
            'Replicates all group names, student allocations and leaders into this activity.',
            style: TextStyle(fontSize: 12.5, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          if (otherActivities.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No other activities available to copy from.'),
              ),
            )
          else ...[
            DropdownButtonFormField<int>(
              value: _selectedSourceActivityId,
              decoration: const InputDecoration(labelText: 'Select Source Activity'),
              items: otherActivities
                  .map(
                    (a) => DropdownMenuItem(
                      value: a.id,
                      child: Text('${a.name} (${a.category})'),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                setState(() => _selectedSourceActivityId = val);
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy Groups to Current Activity'),
              onPressed: _selectedSourceActivityId == null
                  ? null
                  : () async {
                      await prov.copyGroupsFromActivity(_selectedSourceActivityId!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Groups copied successfully!')),
                        );
                        Navigator.pop(context);
                      }
                    },
            ),
          ],
        ],
      ),
    );
  }
}
