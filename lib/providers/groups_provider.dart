import 'dart:math';
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/student.dart';
import '../models/activity_model.dart';
import '../models/group_model.dart';
import '../models/group_member.dart';
import '../models/custom_column_model.dart';
import '../models/milestone_model.dart';
import '../models/evaluation_model.dart';
import '../models/activity_history_model.dart';

enum GroupViewMode {
  groups,
  spreadsheet,
  students,
  kanban,
  compact,
}

enum SequentialOrderType {
  original,
  alphabetical,
  usn,
  reverse,
}

class GroupsProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;

  List<Student> _allStudents = [];
  List<ActivityModel> _activities = [];
  ActivityModel? _currentActivity;
  List<GroupModel> _groups = [];
  List<CustomColumnModel> _customColumns = [];
  Map<String, String> _columnValues = {};
  List<ActivityMilestone> _milestones = [];
  Map<String, GroupMilestoneStatus> _milestoneStatuses = {};
  List<ActivityEvaluationCriteria> _criteria = [];
  Map<String, EvaluationScore> _scores = {};
  List<ActivityHistoryModel> _history = [];

  GroupViewMode _viewMode = GroupViewMode.groups;
  String _searchQuery = '';
  String _categoryFilter = 'All';
  String _statusFilter = 'All';
  String _sortBy = 'number'; // 'number', 'name', 'progress', 'members'
  bool _isLoading = false;

  // Bulk selection
  final Set<int> _selectedGroupIds = {};
  final Set<int> _selectedStudentIds = {};

  GroupsProvider() {
    loadInitialData();
  }

  // Getters
  bool get isLoading => _isLoading;
  List<Student> get allStudents => _allStudents;
  List<ActivityModel> get activities => _activities;
  ActivityModel? get currentActivity => _currentActivity;
  List<GroupModel> get groups => _groups;
  List<CustomColumnModel> get customColumns => _customColumns;
  Map<String, String> get columnValues => _columnValues;
  List<ActivityMilestone> get milestones => _milestones;
  Map<String, GroupMilestoneStatus> get milestoneStatuses => _milestoneStatuses;
  List<ActivityEvaluationCriteria> get criteria => _criteria;
  Map<String, EvaluationScore> get scores => _scores;
  List<ActivityHistoryModel> get history => _history;

  GroupViewMode get viewMode => _viewMode;
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;
  String get statusFilter => _statusFilter;
  String get sortBy => _sortBy;

  Set<int> get selectedGroupIds => _selectedGroupIds;
  Set<int> get selectedStudentIds => _selectedStudentIds;

  // Student allocations
  Set<int> get assignedStudentIds {
    final set = <int>{};
    for (final g in _groups) {
      for (final m in g.members) {
        set.add(m.studentId);
      }
    }
    return set;
  }

  List<Student> get unassignedStudents {
    final assigned = assignedStudentIds;
    return _allStudents.where((s) => !assigned.contains(s.id)).toList();
  }

  int get totalEligibleStudents => _allStudents.length;
  int get assignedCount => assignedStudentIds.length;
  int get unassignedCount => unassignedStudents.length;

  // Filtered & Sorted Groups
  List<GroupModel> get displayedGroups {
    var list = List<GroupModel>.from(_groups);

    // Search
    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((g) {
        final matchesName = g.name.toLowerCase().contains(q);
        final matchesTitle = g.projectTitle.toLowerCase().contains(q);
        final matchesGuide = g.facultyGuide.toLowerCase().contains(q);
        final matchesMembers = g.members.any((m) {
          final s = m.student;
          return s != null &&
              (s.name.toLowerCase().contains(q) || s.usn.toLowerCase().contains(q));
        });
        return matchesName || matchesTitle || matchesGuide || matchesMembers;
      }).toList();
    }

    // Status filter
    if (_statusFilter != 'All') {
      list = list.where((g) => g.status == _statusFilter).toList();
    }

    // Sort
    if (_sortBy == 'name') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else if (_sortBy == 'progress') {
      list.sort((a, b) => b.progressPct.compareTo(a.progressPct));
    } else if (_sortBy == 'members') {
      list.sort((a, b) => b.memberCount.compareTo(a.memberCount));
    } else {
      list.sort((a, b) => a.groupNumber.compareTo(b.groupNumber));
    }

    return list;
  }

  // --- Initial Data Loading ---

  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allStudents = await _db.getAllStudents();
      _activities = await _db.getAllActivities(includeArchived: false);

      if (_activities.isNotEmpty) {
        await selectActivity(_activities.first.id);
      }
    } catch (e) {
      debugPrint('Error loading initial groups data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectActivity(int activityId) async {
    _isLoading = true;
    _selectedGroupIds.clear();
    _selectedStudentIds.clear();
    notifyListeners();

    try {
      _currentActivity = await _db.getActivityById(activityId);
      if (_currentActivity != null) {
        await _loadActivityDetails(_currentActivity!.id);
      }
    } catch (e) {
      debugPrint('Error selecting activity: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadActivityDetails(int activityId) async {
    _groups = await _db.getGroupsForActivity(activityId);
    _customColumns = await _db.getCustomColumnsForActivity(activityId);
    _columnValues = await _db.getCustomColumnValuesForActivity(activityId);
    _milestones = await _db.getMilestonesForActivity(activityId);
    _milestoneStatuses = await _db.getMilestoneStatusesForActivity(activityId);
    _criteria = await _db.getEvaluationCriteria(activityId);
    _scores = await _db.getEvaluationScoresForActivity(activityId);
    _history = await _db.getActivityHistory(activityId);
  }

  // --- View & Filter Modifiers ---

  void setViewMode(GroupViewMode mode) {
    _viewMode = mode;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setCategoryFilter(String cat) {
    _categoryFilter = cat;
    notifyListeners();
  }

  void setStatusFilter(String st) {
    _statusFilter = st;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  // --- Bulk Selection ---

  void toggleSelectGroup(int groupId) {
    if (_selectedGroupIds.contains(groupId)) {
      _selectedGroupIds.remove(groupId);
    } else {
      _selectedGroupIds.add(groupId);
    }
    notifyListeners();
  }

  void selectAllGroups() {
    if (_selectedGroupIds.length == _groups.length) {
      _selectedGroupIds.clear();
    } else {
      _selectedGroupIds.addAll(_groups.map((g) => g.id));
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedGroupIds.clear();
    _selectedStudentIds.clear();
    notifyListeners();
  }

  // --- Activity CRUD ---

  Future<int> createActivity(ActivityModel activity, {List<String>? defaultMilestones}) async {
    final id = await _db.insertActivity(activity);
    final fullActivity = activity.copyWith(id: id);
    _activities.insert(0, fullActivity);

    // Insert default milestones if provided
    if (defaultMilestones != null && defaultMilestones.isNotEmpty) {
      for (int i = 0; i < defaultMilestones.length; i++) {
        await _db.insertMilestone(ActivityMilestone(
          id: 0,
          activityId: id,
          title: defaultMilestones[i],
          displayOrder: i + 1,
        ));
      }
    }

    // Insert standard evaluation criteria
    for (int i = 0; i < ActivityEvaluationCriteria.defaultCriteria.length; i++) {
      await _db.insertEvaluationCriteria(ActivityEvaluationCriteria(
        id: 0,
        activityId: id,
        title: ActivityEvaluationCriteria.defaultCriteria[i],
        maxMarks: 10.0,
        displayOrder: i + 1,
      ));
    }

    await selectActivity(id);
    return id;
  }

  Future<void> updateActivity(ActivityModel activity) async {
    await _db.updateActivity(activity);
    final idx = _activities.indexWhere((a) => a.id == activity.id);
    if (idx != -1) {
      _activities[idx] = activity;
    }
    if (_currentActivity?.id == activity.id) {
      _currentActivity = activity;
    }
    notifyListeners();
  }

  Future<void> deleteActivity(int activityId) async {
    await _db.deleteActivity(activityId);
    _activities.removeWhere((a) => a.id == activityId);
    if (_currentActivity?.id == activityId) {
      _currentActivity = _activities.isNotEmpty ? _activities.first : null;
      if (_currentActivity != null) {
        await _loadActivityDetails(_currentActivity!.id);
      } else {
        _groups.clear();
      }
    }
    notifyListeners();
  }

  Future<void> togglePinActivity(int activityId) async {
    final a = _activities.firstWhere((act) => act.id == activityId);
    final newPinned = !a.isPinned;
    await _db.togglePinActivity(activityId, newPinned);
    final idx = _activities.indexWhere((act) => act.id == activityId);
    if (idx != -1) {
      _activities[idx] = a.copyWith(isPinned: newPinned);
    }
    if (_currentActivity?.id == activityId) {
      _currentActivity = _currentActivity!.copyWith(isPinned: newPinned);
    }
    _activities.sort((x, y) => (y.isPinned ? 1 : 0).compareTo(x.isPinned ? 1 : 0));
    notifyListeners();
  }

  Future<void> toggleArchiveActivity(int activityId) async {
    final a = _activities.firstWhere((act) => act.id == activityId);
    final newArchived = !a.isArchived;
    await _db.toggleArchiveActivity(activityId, newArchived);
    _activities.removeWhere((act) => act.id == activityId);
    if (_currentActivity?.id == activityId) {
      _currentActivity = _activities.isNotEmpty ? _activities.first : null;
      if (_currentActivity != null) {
        await _loadActivityDetails(_currentActivity!.id);
      } else {
        _groups.clear();
      }
    }
    notifyListeners();
  }

  Future<void> toggleLockActivity(int activityId) async {
    final a = _activities.firstWhere((act) => act.id == activityId);
    final newLocked = !a.isLocked;
    await _db.toggleLockActivity(activityId, newLocked);
    final idx = _activities.indexWhere((act) => act.id == activityId);
    if (idx != -1) {
      _activities[idx] = a.copyWith(isLocked: newLocked);
    }
    if (_currentActivity?.id == activityId) {
      _currentActivity = _currentActivity!.copyWith(isLocked: newLocked);
    }
    notifyListeners();
  }

  // --- Group Management CRUD ---

  Future<int> createGroup({
    required String name,
    List<int> studentIds = const [],
    int? leaderId,
    String projectTitle = '',
    String problemStatement = '',
    String facultyGuide = '',
  }) async {
    if (_currentActivity == null) return 0;
    final actId = _currentActivity!.id;
    final nextNumber = _groups.isNotEmpty
        ? (_groups.map((g) => g.groupNumber).reduce(max) + 1)
        : 1;

    final now = DateTime.now().toIso8601String();
    final newGroup = GroupModel(
      id: 0,
      activityId: actId,
      groupNumber: nextNumber,
      name: name.trim().isNotEmpty ? name.trim() : 'Group ${nextNumber.toString().padLeft(2, "0")}',
      projectTitle: projectTitle,
      problemStatement: problemStatement,
      facultyGuide: facultyGuide,
      leaderStudentId: leaderId,
      createdAt: now,
      updatedAt: now,
    );

    final groupId = await _db.insertGroup(newGroup);

    // Assign members
    for (final sId in studentIds) {
      await _db.addStudentToGroup(
        activityId: actId,
        groupId: groupId,
        studentId: sId,
        isLeader: sId == leaderId,
      );
    }

    if (leaderId != null && !studentIds.contains(leaderId)) {
      await _db.addStudentToGroup(
        activityId: actId,
        groupId: groupId,
        studentId: leaderId,
        isLeader: true,
      );
    }

    await _loadActivityDetails(actId);
    notifyListeners();
    return groupId;
  }

  Future<void> updateGroupDetails(GroupModel group) async {
    await _db.updateGroup(group);
    await _db.insertActivityHistory(
      activityId: group.activityId,
      actionType: 'group_updated',
      description: 'Group "${group.name}" details updated',
    );
    if (_currentActivity != null) {
      await _loadActivityDetails(_currentActivity!.id);
    }
    notifyListeners();
  }

  Future<void> deleteGroup(int groupId) async {
    if (_currentActivity == null) return;
    await _db.deleteGroup(groupId, _currentActivity!.id);
    await _loadActivityDetails(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> addStudentsToGroup(int groupId, List<int> studentIds) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    for (final sId in studentIds) {
      await _db.addStudentToGroup(
        activityId: actId,
        groupId: groupId,
        studentId: sId,
      );
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  Future<void> removeStudentFromGroup(int groupId, int studentId) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;
    await _db.removeStudentFromGroup(
      activityId: actId,
      groupId: groupId,
      studentId: studentId,
    );
    await _loadActivityDetails(actId);
    notifyListeners();
  }

  Future<void> setLeader(int groupId, int studentId) async {
    if (_currentActivity == null) return;
    await _db.setGroupLeader(
      activityId: _currentActivity!.id,
      groupId: groupId,
      studentId: studentId,
    );
    await _loadActivityDetails(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> moveStudent(int studentId, int fromGroupId, int toGroupId) async {
    if (_currentActivity == null) return;
    await _db.moveStudentBetweenGroups(
      activityId: _currentActivity!.id,
      studentId: studentId,
      fromGroupId: fromGroupId,
      toGroupId: toGroupId,
    );
    await _loadActivityDetails(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> swapStudents(
      int studentAId, int groupAId, int studentBId, int groupBId) async {
    if (_currentActivity == null) return;
    await _db.swapStudentsBetweenGroups(
      activityId: _currentActivity!.id,
      studentAId: studentAId,
      groupAId: groupAId,
      studentBId: studentBId,
      groupBId: groupBId,
    );
    await _loadActivityDetails(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> renumberGroups({String prefix = 'Group '}) async {
    if (_currentActivity == null) return;
    for (int i = 0; i < _groups.length; i++) {
      final g = _groups[i];
      final newNum = i + 1;
      final newName = '$prefix${newNum.toString().padLeft(2, '0')}';
      await _db.updateGroup(g.copyWith(groupNumber: newNum, name: newName));
    }
    await _loadActivityDetails(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> mergeGroups(List<int> groupIdsToMerge, String mergedName) async {
    if (_currentActivity == null || groupIdsToMerge.length < 2) return;
    final actId = _currentActivity!.id;

    // Pick first group as destination
    final destGroupId = groupIdsToMerge.first;
    final otherGroupIds = groupIdsToMerge.skip(1).toList();

    for (final otherId in otherGroupIds) {
      final otherGroup = _groups.firstWhere((g) => g.id == otherId);
      for (final member in otherGroup.members) {
        await _db.moveStudentBetweenGroups(
          activityId: actId,
          studentId: member.studentId,
          fromGroupId: otherId,
          toGroupId: destGroupId,
        );
      }
      await _db.deleteGroup(otherId, actId);
    }

    final destGroup = _groups.firstWhere((g) => g.id == destGroupId);
    await _db.updateGroup(destGroup.copyWith(name: mergedName));

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  Future<void> splitGroup(int groupId, int newGroupsCount) async {
    if (_currentActivity == null || newGroupsCount < 2) return;
    final actId = _currentActivity!.id;
    final group = _groups.firstWhere((g) => g.id == groupId);
    final members = List<GroupMember>.from(group.members);

    if (members.length < newGroupsCount) return;

    final chunkSize = (members.length / newGroupsCount).ceil();

    for (int i = 1; i < newGroupsCount; i++) {
      final startIndex = i * chunkSize;
      if (startIndex >= members.length) break;
      final chunkMembers = members.skip(startIndex).take(chunkSize).toList();

      final newGroupId = await createGroup(
        name: '${group.name} - Part ${i + 1}',
        projectTitle: group.projectTitle,
        facultyGuide: group.facultyGuide,
      );

      for (final m in chunkMembers) {
        await _db.moveStudentBetweenGroups(
          activityId: actId,
          studentId: m.studentId,
          fromGroupId: groupId,
          toGroupId: newGroupId,
        );
      }
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  // --- Advanced Group Creation Engine ---

  /// Automatic Random Grouping
  Future<void> generateRandomGroups({
    int? targetNumGroups,
    int? targetStudentsPerGroup,
    bool preserveExisting = false,
    List<int> excludedStudentIds = const [],
    String groupPrefix = 'Group ',
  }) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    List<Student> pool = preserveExisting
        ? unassignedStudents
        : List<Student>.from(_allStudents);

    // Filter out exclusions
    if (excludedStudentIds.isNotEmpty) {
      pool = pool.where((s) => !excludedStudentIds.contains(s.id)).toList();
    }

    if (pool.isEmpty) return;

    // Shuffle
    final random = Random();
    pool.shuffle(random);

    int numGroups = targetNumGroups ?? 0;
    if (numGroups <= 0 && targetStudentsPerGroup != null && targetStudentsPerGroup > 0) {
      numGroups = (pool.length / targetStudentsPerGroup).ceil();
    }
    if (numGroups <= 0) {
      numGroups = (pool.length / (_currentActivity!.preferredGroupSize > 0 ? _currentActivity!.preferredGroupSize : 4)).ceil();
    }
    numGroups = max(1, numGroups);

    // If not preserving existing, delete previous groups
    if (!preserveExisting) {
      for (final g in _groups) {
        await _db.deleteGroup(g.id, actId);
      }
    }

    // Create groups and round-robin allocate
    final List<int> createdGroupIds = [];
    final startNum = preserveExisting ? (_groups.length + 1) : 1;

    for (int i = 0; i < numGroups; i++) {
      final gNum = startNum + i;
      final gName = '$groupPrefix${gNum.toString().padLeft(2, '0')}';
      final gid = await createGroup(name: gName);
      createdGroupIds.add(gid);
    }

    for (int i = 0; i < pool.length; i++) {
      final gid = createdGroupIds[i % numGroups];
      final s = pool[i];
      final isLeader = (i < numGroups); // first student in each group is initial leader
      await _db.addStudentToGroup(
        activityId: actId,
        groupId: gid,
        studentId: s.id,
        isLeader: isLeader,
      );
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  /// Sequential Grouping
  Future<void> generateSequentialGroups({
    required SequentialOrderType orderType,
    int? targetNumGroups,
    int? targetStudentsPerGroup,
    bool preserveExisting = false,
    String groupPrefix = 'Group ',
  }) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    List<Student> pool = preserveExisting
        ? unassignedStudents
        : List<Student>.from(_allStudents);

    switch (orderType) {
      case SequentialOrderType.alphabetical:
        pool.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SequentialOrderType.usn:
        pool.sort((a, b) => a.usn.compareTo(b.usn));
        break;
      case SequentialOrderType.reverse:
        pool.sort((a, b) => b.id.compareTo(a.id));
        break;
      case SequentialOrderType.original:
        pool.sort((a, b) => a.id.compareTo(b.id));
        break;
    }

    int numGroups = targetNumGroups ?? 0;
    if (numGroups <= 0 && targetStudentsPerGroup != null && targetStudentsPerGroup > 0) {
      numGroups = (pool.length / targetStudentsPerGroup).ceil();
    }
    if (numGroups <= 0) {
      numGroups = (pool.length / (_currentActivity!.preferredGroupSize > 0 ? _currentActivity!.preferredGroupSize : 4)).ceil();
    }
    numGroups = max(1, numGroups);

    if (!preserveExisting) {
      for (final g in _groups) {
        await _db.deleteGroup(g.id, actId);
      }
    }

    final List<int> createdGroupIds = [];
    final startNum = preserveExisting ? (_groups.length + 1) : 1;
    final chunkSize = (pool.length / numGroups).ceil();

    for (int i = 0; i < numGroups; i++) {
      final gNum = startNum + i;
      final gName = '$groupPrefix${gNum.toString().padLeft(2, '0')}';
      final gid = await createGroup(name: gName);
      createdGroupIds.add(gid);

      final chunk = pool.skip(i * chunkSize).take(chunkSize).toList();
      for (int c = 0; c < chunk.length; c++) {
        await _db.addStudentToGroup(
          activityId: actId,
          groupId: gid,
          studentId: chunk[c].id,
          isLeader: c == 0,
        );
      }
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  /// Balanced Grouping (Snake-Draft based on user numerical scores)
  Future<void> generateBalancedGroups({
    required Map<int, double> studentScores, // studentId -> score
    int? targetNumGroups,
    String groupPrefix = 'Group ',
  }) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    final pool = List<Student>.from(_allStudents);
    // Sort descending by score
    pool.sort((a, b) {
      final scoreA = studentScores[a.id] ?? 0.0;
      final scoreB = studentScores[b.id] ?? 0.0;
      return scoreB.compareTo(scoreA);
    });

    int numGroups = targetNumGroups ??
        (pool.length / (_currentActivity!.preferredGroupSize > 0 ? _currentActivity!.preferredGroupSize : 4)).ceil();
    numGroups = max(1, numGroups);

    for (final g in _groups) {
      await _db.deleteGroup(g.id, actId);
    }

    final List<int> createdGroupIds = [];
    for (int i = 0; i < numGroups; i++) {
      final gNum = i + 1;
      final gName = '$groupPrefix${gNum.toString().padLeft(2, '0')}';
      final gid = await createGroup(name: gName);
      createdGroupIds.add(gid);
    }

    // Snake Draft Allocation
    // Round 0: 0, 1, 2, ... K-1
    // Round 1: K-1, K-2, ... 0
    bool ascending = true;
    int groupIndex = 0;

    for (int i = 0; i < pool.length; i++) {
      final gid = createdGroupIds[groupIndex];
      final s = pool[i];
      await _db.addStudentToGroup(
        activityId: actId,
        groupId: gid,
        studentId: s.id,
        isLeader: i < numGroups,
      );

      if (ascending) {
        if (groupIndex == numGroups - 1) {
          ascending = false;
        } else {
          groupIndex++;
        }
      } else {
        if (groupIndex == 0) {
          ascending = true;
        } else {
          groupIndex--;
        }
      }
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  /// Copy groups from another activity
  Future<void> copyGroupsFromActivity(int sourceActivityId) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    final sourceGroups = await _db.getGroupsForActivity(sourceActivityId);

    for (final sg in sourceGroups) {
      final newGroupId = await createGroup(
        name: sg.name,
        projectTitle: sg.projectTitle,
        facultyGuide: sg.facultyGuide,
      );

      for (final member in sg.members) {
        await _db.addStudentToGroup(
          activityId: actId,
          groupId: newGroupId,
          studentId: member.studentId,
          isLeader: member.isLeader,
        );
      }
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }

  // --- Custom Columns Operations ---

  Future<void> addCustomColumn(CustomColumnModel col) async {
    if (_currentActivity == null) return;
    await _db.insertCustomColumn(col);
    _customColumns = await _db.getCustomColumnsForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> updateCustomColumn(CustomColumnModel col) async {
    if (_currentActivity == null) return;
    await _db.updateCustomColumn(col);
    _customColumns = await _db.getCustomColumnsForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> deleteCustomColumn(int colId) async {
    if (_currentActivity == null) return;
    await _db.deleteCustomColumn(colId);
    _customColumns = await _db.getCustomColumnsForActivity(_currentActivity!.id);
    _columnValues = await _db.getCustomColumnValuesForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> setColumnValue({
    required int columnId,
    required int groupId,
    int? studentId,
    required String value,
  }) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    await _db.setCustomColumnValue(
      columnId: columnId,
      activityId: actId,
      groupId: groupId,
      studentId: studentId,
      value: value,
    );

    final key = studentId != null ? '$columnId-$groupId-$studentId' : '$columnId-$groupId';
    _columnValues[key] = value;
    notifyListeners();
  }

  // --- Milestones Operations ---

  Future<void> addMilestone(ActivityMilestone milestone) async {
    if (_currentActivity == null) return;
    await _db.insertMilestone(milestone);
    _milestones = await _db.getMilestonesForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> deleteMilestone(int milestoneId) async {
    if (_currentActivity == null) return;
    await _db.deleteMilestone(milestoneId);
    _milestones = await _db.getMilestonesForActivity(_currentActivity!.id);
    _milestoneStatuses = await _db.getMilestoneStatusesForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> toggleGroupMilestone(int groupId, int milestoneId, bool isCompleted, {String? remarks}) async {
    if (_currentActivity == null) return;
    await _db.setGroupMilestoneStatus(
      groupId: groupId,
      milestoneId: milestoneId,
      isCompleted: isCompleted,
      remarks: remarks,
    );

    // Calculate progress automatically based on completed milestones
    _milestoneStatuses = await _db.getMilestoneStatusesForActivity(_currentActivity!.id);
    final group = _groups.firstWhere((g) => g.id == groupId);

    if (!group.isManualProgress && _milestones.isNotEmpty) {
      int completedCount = 0;
      for (final m in _milestones) {
        if (_milestoneStatuses['$groupId-${m.id}']?.isCompleted == true) {
          completedCount++;
        }
      }
      final newProgress = (completedCount / _milestones.length) * 100.0;
      await updateGroupDetails(group.copyWith(progressPct: newProgress));
    } else {
      notifyListeners();
    }
  }

  // --- Evaluation Criteria & Scores Operations ---

  Future<void> addEvaluationCriteria(ActivityEvaluationCriteria cr) async {
    if (_currentActivity == null) return;
    await _db.insertEvaluationCriteria(cr);
    _criteria = await _db.getEvaluationCriteria(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> deleteEvaluationCriteria(int criteriaId) async {
    if (_currentActivity == null) return;
    await _db.deleteEvaluationCriteria(criteriaId);
    _criteria = await _db.getEvaluationCriteria(_currentActivity!.id);
    _scores = await _db.getEvaluationScoresForActivity(_currentActivity!.id);
    notifyListeners();
  }

  Future<void> setScore({
    required int criteriaId,
    required int groupId,
    int? studentId,
    required double marks,
    String? remarks,
  }) async {
    if (_currentActivity == null) return;
    await _db.setEvaluationScore(
      criteriaId: criteriaId,
      groupId: groupId,
      studentId: studentId,
      marks: marks,
      remarks: remarks,
    );

    final key = studentId != null ? '$criteriaId-$groupId-$studentId' : '$criteriaId-$groupId';
    _scores[key] = EvaluationScore(
      id: 0,
      criteriaId: criteriaId,
      groupId: groupId,
      studentId: studentId,
      marksObtained: marks,
      remarks: remarks ?? '',
      updatedAt: DateTime.now().toIso8601String(),
    );
    notifyListeners();
  }

  // --- Bulk Operations ---

  Future<void> bulkUpdateStatus(List<int> groupIds, String newStatus) async {
    for (final gid in groupIds) {
      final g = _groups.firstWhere((item) => item.id == gid);
      await _db.updateGroup(g.copyWith(status: newStatus));
    }
    if (_currentActivity != null) {
      await _loadActivityDetails(_currentActivity!.id);
    }
    _selectedGroupIds.clear();
    notifyListeners();
  }

  Future<void> bulkUpdateFacultyGuide(List<int> groupIds, String newGuide) async {
    for (final gid in groupIds) {
      final g = _groups.firstWhere((item) => item.id == gid);
      await _db.updateGroup(g.copyWith(facultyGuide: newGuide));
    }
    if (_currentActivity != null) {
      await _loadActivityDetails(_currentActivity!.id);
    }
    _selectedGroupIds.clear();
    notifyListeners();
  }

  Future<void> bulkDeleteGroups(List<int> groupIds) async {
    if (_currentActivity == null) return;
    for (final gid in groupIds) {
      await _db.deleteGroup(gid, _currentActivity!.id);
    }
    await _loadActivityDetails(_currentActivity!.id);
    _selectedGroupIds.clear();
    notifyListeners();
  }

  // --- CSV Import ---

  Future<void> applyImportedAllocations(Map<String, List<String>> groupToUsns) async {
    if (_currentActivity == null) return;
    final actId = _currentActivity!.id;

    // Create a map from USN to Student ID
    final usnToStudent = <String, Student>{};
    for (final s in _allStudents) {
      usnToStudent[s.usn.toUpperCase()] = s;
      final clean = s.usn.replaceAll('-T', '').toUpperCase();
      usnToStudent[clean] = s;
    }

    for (final entry in groupToUsns.entries) {
      final groupName = entry.key;
      final usns = entry.value;

      final gid = await createGroup(name: groupName);

      for (int i = 0; i < usns.length; i++) {
        final usn = usns[i].toUpperCase();
        final student = usnToStudent[usn];
        if (student != null) {
          await _db.addStudentToGroup(
            activityId: actId,
            groupId: gid,
            studentId: student.id,
            isLeader: i == 0,
          );
        }
      }
    }

    await _loadActivityDetails(actId);
    notifyListeners();
  }
}
