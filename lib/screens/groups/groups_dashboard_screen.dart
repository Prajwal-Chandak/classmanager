import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/groups_provider.dart';
import '../../models/activity_model.dart';
import '../../theme/app_colors.dart';
import 'activity_detail_screen.dart';
import 'activity_form_screen.dart';

class GroupsDashboardScreen extends StatefulWidget {
  const GroupsDashboardScreen({Key? key}) : super(key: key);

  @override
  State<GroupsDashboardScreen> createState() => _GroupsDashboardScreenState();
}

class _GroupsDashboardScreenState extends State<GroupsDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openActivity(ActivityModel activity) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActivityDetailScreen(activityId: activity.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<GroupsProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final allActivities = prov.activities;
    final totalActivities = allActivities.length;
    final activeActivities = allActivities.where((a) => !a.isLocked).length;
    final totalGroupsAcrossActivities = prov.groups.length;

    // Filter by search query & category
    final q = prov.searchQuery.toLowerCase();
    final cat = prov.categoryFilter;

    var filtered = allActivities.where((a) {
      if (cat != 'All' && a.category != cat) return false;
      if (q.isNotEmpty) {
        final matchesName = a.name.toLowerCase().contains(q);
        final matchesSubject = a.subjectName.toLowerCase().contains(q);
        final matchesFaculty = a.facultyCoordinator.toLowerCase().contains(q);
        return matchesName || matchesSubject || matchesFaculty;
      }
      return true;
    }).toList();

    final pinnedActivities = filtered.where((a) => a.isPinned).toList();
    final otherActivities = filtered.where((a) => !a.isPinned).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups & Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create Activity',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ActivityFormScreen(
                    onSave: (newAct, defaultMilestones) =>
                        prov.createActivity(newAct, defaultMilestones: defaultMilestones),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: prov.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Top Metrics Cards Row
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCard(
                        context,
                        title: 'Activities',
                        value: '$totalActivities',
                        subtitle: '$activeActivities Active',
                        color: AppColors.primary,
                        icon: Icons.hub_outlined,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildMetricCard(
                        context,
                        title: 'Assigned',
                        value: '${prov.assignedCount}',
                        subtitle: '${prov.unassignedCount} Unassigned',
                        color: AppColors.success,
                        icon: Icons.groups_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (val) => prov.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search activities, subjects, faculty...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              prov.setSearchQuery('');
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'All',
                      'Mini Project',
                      'Major Project',
                      'Community Project',
                      'Lab Groups',
                      'Seminar',
                      'Presentation',
                      'Assignment',
                      'Hackathon',
                    ].map((c) {
                      final isSelected = prov.categoryFilter == c;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(c, style: const TextStyle(fontSize: 12)),
                          selected: isSelected,
                          onSelected: (_) => prov.setCategoryFilter(c),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Pinned Activities Section
                if (pinnedActivities.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(Icons.push_pin, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'PINNED ACTIVITIES (${pinnedActivities.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final a in pinnedActivities)
                    _buildActivityCard(context, a, prov, isDark),
                  const SizedBox(height: 14),
                ],

                // All Activities Section
                Text(
                  'ALL ACTIVITIES (${otherActivities.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),

                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.workspaces_outline, size: 54, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          const Text(
                            'No activities found',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text('Tap "+" at the top to create your first grouping activity',
                              style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  for (final a in otherActivities)
                    _buildActivityCard(context, a, prov, isDark),

                const SizedBox(height: 80),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Activity'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ActivityFormScreen(
                onSave: (newAct, defaultMilestones) =>
                    prov.createActivity(newAct, defaultMilestones: defaultMilestones),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityCard(
      BuildContext context, ActivityModel a, GroupsProvider prov, bool isDark) {
    final cardColor = Color(int.parse(a.colorHex.replaceFirst('#', '0xFF')));

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: InkWell(
        onTap: () => _openActivity(a),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: cardColor.withOpacity(0.15),
                    child: Icon(Icons.workspaces, size: 18, color: cardColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                a.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (a.isPinned)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(Icons.push_pin, size: 14, color: AppColors.primary),
                              ),
                            if (a.isLocked)
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Icon(Icons.lock, size: 14, color: Colors.grey),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${a.category}${a.subjectName.isNotEmpty ? " • ${a.subjectName}" : ""}',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _openActivity(a),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Preferred Size: ${a.preferredGroupSize} students',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                  ),
                  if (a.deadline.isNotEmpty)
                    Text(
                      'Due: ${a.deadline}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warning,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
