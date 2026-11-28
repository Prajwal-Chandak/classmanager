import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/student.dart';
import '../../theme/app_colors.dart';

class GroupCard extends StatefulWidget {
  final GroupModel group;
  final bool isSelected;
  final VoidCallback onToggleSelect;
  final VoidCallback onTap;
  final Function(String newStatus) onStatusChange;
  final Function(int studentId) onRemoveMember;
  final Function(int studentId) onSetLeader;
  final VoidCallback onAddMember;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const GroupCard({
    Key? key,
    required this.group,
    this.isSelected = false,
    required this.onToggleSelect,
    required this.onTap,
    required this.onStatusChange,
    required this.onRemoveMember,
    required this.onSetLeader,
    required this.onAddMember,
    required this.onDelete,
    required this.onEdit,
  }) : super(key: key);

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  bool _isExpanded = true;

  Color _getStatusColor(String status, bool isDark) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'submitted':
        return AppColors.success;
      case 'in progress':
        return AppColors.primary;
      case 'under review':
      case 'planning':
        return AppColors.warning;
      case 'not started':
      default:
        return isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _getStatusColor(widget.group.status, isDark);
    final leader = widget.group.leader;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: widget.isSelected
              ? AppColors.primary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: widget.isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Checkbox + Group Name & Number + Status Pill + Menu
              Row(
                children: [
                  // Select checkbox
                  InkWell(
                    onTap: widget.onToggleSelect,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: widget.isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: widget.isSelected
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder),
                            width: 1.5,
                          ),
                        ),
                        child: widget.isSelected
                            ? const Icon(Icons.check,
                                size: 14, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),

                  // Group Name & Number
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.group.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '#${widget.group.groupNumber}',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.group.projectTitle.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              widget.group.projectTitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.lightTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Status Dropdown Pill
                  PopupMenuButton<String>(
                    onSelected: widget.onStatusChange,
                    itemBuilder: (ctx) => GroupModel.statuses
                        .map(
                          (st) => PopupMenuItem(
                            value: st,
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(st, isDark),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(st),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.getStatusBgColor(statusColor, isDark),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: statusColor.withOpacity(0.35), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.group.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down,
                              size: 14, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),

                  // Overflow menu
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'edit') widget.onEdit();
                      if (val == 'add') widget.onAddMember();
                      if (val == 'delete') widget.onDelete();
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Edit Group'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'add',
                        child: Row(
                          children: [
                            Icon(Icons.person_add_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Add Members'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                size: 18, color: AppColors.danger),
                            SizedBox(width: 8),
                            Text('Delete Group',
                                style: TextStyle(color: AppColors.danger)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Faculty Guide & Notes Row
              if (widget.group.facultyGuide.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.person_pin_outlined,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Guide: ${widget.group.facultyGuide}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 10),

              // Progress bar
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: widget.group.progressPct / 100.0,
                        minHeight: 5,
                        backgroundColor: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.success),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.group.progressPct.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),

              // Team Members Section (Collapsible)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Team Members (${widget.group.memberCount})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.add, size: 14),
                        label: const Text('Add', style: TextStyle(fontSize: 11)),
                        onPressed: widget.onAddMember,
                      ),
                      IconButton(
                        icon: Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 18,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () =>
                            setState(() => _isExpanded = !_isExpanded),
                      ),
                    ],
                  ),
                ],
              ),

              if (_isExpanded) ...[
                const SizedBox(height: 6),
                if (widget.group.members.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      'No students assigned yet. Tap "+ Add" to assign students.',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? AppColors.darkTextMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.group.members.map((m) {
                      final isLeader = m.isLeader ||
                          m.studentId == widget.group.leaderStudentId;
                      final s = m.student;
                      final name = s?.name ?? 'Student ${m.studentId}';
                      final usn = s?.usn ?? '';

                      return InkWell(
                        onLongPress: () {
                          _showMemberOptions(context, m);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isLeader
                                ? (isDark
                                    ? const Color(0xFF312E81)
                                    : const Color(0xFFEEF2FF))
                                : (isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isLeader
                                  ? AppColors.primary
                                  : (isDark
                                      ? AppColors.darkBorder
                                      : AppColors.lightBorder),
                              width: isLeader ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isLeader) ...[
                                const Icon(Icons.star,
                                    size: 13, color: Color(0xFFEAB308)),
                                const SizedBox(width: 4),
                              ],
                              Text(
                                name,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: isLeader
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isLeader
                                      ? AppColors.primary
                                      : (isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.lightTextPrimary),
                                ),
                              ),
                              if (usn.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '(${usn.replaceAll("-T", "")})',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                ),
                              ],
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => widget.onRemoveMember(m.studentId),
                                child: Icon(
                                  Icons.close,
                                  size: 12,
                                  color: isDark
                                      ? AppColors.darkTextMuted
                                      : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showMemberOptions(BuildContext context, dynamic member) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.student?.name ?? 'Member',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(member.student?.usn ?? '', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.star_outline, color: Color(0xFFEAB308)),
              title: const Text('Make Group Leader'),
              onTap: () {
                Navigator.pop(ctx);
                widget.onSetLeader(member.studentId);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined,
                  color: AppColors.danger),
              title: const Text('Remove from Group',
                  style: TextStyle(color: AppColors.danger)),
              onTap: () {
                Navigator.pop(ctx);
                widget.onRemoveMember(member.studentId);
              },
            ),
          ],
        ),
      ),
    );
  }
}
