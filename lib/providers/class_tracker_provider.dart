import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/student.dart';
import '../models/task_model.dart';
import '../models/task_record.dart';
import '../models/class_info.dart';
import '../models/report_data.dart';
import '../services/preferences_service.dart';

class ClassTrackerProvider extends ChangeNotifier {
  final AppDatabase _db = AppDatabase.instance;
  final PreferencesService _prefs;

  List<Student> _students = [];
  List<TaskModel> _tasks = [];
  TaskModel? _currentTask;
  Map<int, TaskRecord> _currentRecords = {};
  Map<int, Map<int, TaskRecord>> _allRecords = {};
  ClassInfo _classInfo = const ClassInfo();

  String _searchQuery = '';
  String _filterStatus = '*'; // '*' = All, '!' = With comments, or option value
  String _sortBy = 'o'; // 'o' = Original, 'u' = USN, 'n' = Name
  bool _pendingOnly = false;
  bool _isLoading = true;

  ClassTrackerProvider(this._prefs) {
    _sortBy = _prefs.getSortPreference();
    loadInitialData();
  }

  // Getters
  bool get isLoading => _isLoading;
  List<Student> get allStudents => _students;
  List<TaskModel> get allTasks => _tasks;
  TaskModel? get currentTask => _currentTask;
  Map<int, TaskRecord> get currentRecords => _currentRecords;
  Map<int, Map<int, TaskRecord>> get allRecords => _allRecords;
  ClassInfo get classInfo => _classInfo;
  String get searchQuery => _searchQuery;
  String get filterStatus => _filterStatus;
  String get sortBy => _sortBy;
  bool get pendingOnly => _pendingOnly;

  // Filtered & Sorted Student List
  List<Student> get displayedStudents {
    if (_currentTask == null) return [];

    final list = List<Student>.from(_students);

    // 1. Sort
    if (_sortBy == 'u') {
      list.sort((a, b) => _compareUsn(a.usn, b.usn));
    } else if (_sortBy == 'n') {
      list.sort((a, b) => a.name.compareTo(b.name));
    } else {
      list.sort((a, b) => a.id.compareTo(b.id));
    }

    // 2. Filter & Search
    final q = _searchQuery.trim().toLowerCase();
    final curTask = _currentTask!;

    return list.where((student) {
      final rec = _currentRecords[student.id];
      final status = rec?.status ?? curTask.defaultOption;
      final comment = rec?.comment ?? '';

      // Search match
      if (q.isNotEmpty) {
        final matches = student.name.toLowerCase().contains(q) ||
            student.usn.toLowerCase().contains(q) ||
            comment.toLowerCase().contains(q);
        if (!matches) return false;
      }

      // Filter status
      if (_filterStatus == '!') {
        if (comment.isEmpty) return false;
      } else if (_filterStatus != '*') {
        if (status != _filterStatus) return false;
      }

      // Pending only filter
      if (_pendingOnly) {
        if (status == curTask.options.first) return false;
      }

      return true;
    }).toList();
  }

  // Natural comparison for USNs (handles numeric suffixes properly)
  int _compareUsn(String a, String b) {
    return a.compareTo(b);
  }

  // Statistics for Current Task
  TaskStats get currentStats {
    if (_currentTask == null) {
      return const TaskStats(
        totalStudents: 0,
        statusCounts: {},
        commentsCount: 0,
        completionPercentage: 0,
      );
    }

    final curTask = _currentTask!;
    final counts = <String, int>{};
    for (final opt in curTask.options) {
      counts[opt] = 0;
    }

    int commentsCount = 0;
    for (final student in _students) {
      final rec = _currentRecords[student.id];
      final status = rec?.status ?? curTask.defaultOption;
      counts[status] = (counts[status] ?? 0) + 1;
      if (rec != null && rec.comment.isNotEmpty) {
        commentsCount++;
      }
    }

    final total = _students.length;
    final completed = counts.isNotEmpty ? counts.values.first : 0;
    final percentage = total > 0 ? (completed / total) * 100 : 0.0;

    return TaskStats(
      totalStudents: total,
      statusCounts: counts,
      commentsCount: commentsCount,
      completionPercentage: percentage,
    );
  }

  // Load All Data from SQLite
  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _students = await _db.getAllStudents();
      _tasks = await _db.getAllTasks();
      _classInfo = await _db.getClassInfo();

      final savedTaskId = await _db.getCurrentTaskId();
      if (_tasks.isNotEmpty) {
        _currentTask = _tasks.firstWhere(
          (t) => t.id == savedTaskId,
          orElse: () => _tasks.first,
        );
      }

      // Preload records for all tasks
      _allRecords.clear();
      for (final t in _tasks) {
        _allRecords[t.id] = await _db.getRecordsForTask(t.id);
      }

      if (_currentTask != null) {
        _currentRecords = _allRecords[_currentTask!.id] ?? {};
      }
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Switch Current Task
  Future<void> switchTask(int taskId) async {
    final task = _tasks.firstWhere((t) => t.id == taskId, orElse: () => _tasks.first);
    _currentTask = task;
    _filterStatus = '*';
    _currentRecords = _allRecords[task.id] ?? {};
    await _db.setCurrentTaskId(task.id);
    notifyListeners();
  }

  // Create Task
  Future<void> createTask(TaskModel newTask) async {
    final id = await _db.insertTask(newTask);
    final taskWithId = newTask.copyWith(id: id);
    _tasks.insert(0, taskWithId);
    _allRecords[id] = {};
    _currentTask = taskWithId;
    _currentRecords = {};
    _filterStatus = '*';
    await _db.setCurrentTaskId(id);
    notifyListeners();
  }

  // Update Task
  Future<void> updateTask(TaskModel updatedTask) async {
    await _db.updateTask(updatedTask);
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
    }
    if (_currentTask?.id == updatedTask.id) {
      _currentTask = updatedTask;
    }
    notifyListeners();
  }

  // Delete Task
  Future<bool> deleteTask(int taskId) async {
    if (_tasks.length <= 1) {
      return false; // Prevent deleting the last remaining task
    }

    await _db.deleteTask(taskId);
    _tasks.removeWhere((t) => t.id == taskId);
    _allRecords.remove(taskId);

    if (_currentTask?.id == taskId) {
      _currentTask = _tasks.first;
      _currentRecords = _allRecords[_currentTask!.id] ?? {};
      await _db.setCurrentTaskId(_currentTask!.id);
    }
    notifyListeners();
    return true;
  }

  // Reset Current Task records
  Future<void> resetCurrentTaskRecords() async {
    if (_currentTask == null) return;
    await _db.resetTaskRecords(_currentTask!.id);
    _currentRecords.clear();
    _allRecords[_currentTask!.id] = {};
    notifyListeners();
  }

  // Update Status for a Student
  Future<void> setStudentStatus(int studentId, String status) async {
    if (_currentTask == null) return;
    final taskId = _currentTask!.id;

    await _db.setRecordStatus(
      taskId: taskId,
      studentId: studentId,
      status: status,
    );

    final existing = _currentRecords[studentId];
    final updated = existing != null
        ? existing.copyWith(status: status)
        : TaskRecord(taskId: taskId, studentId: studentId, status: status);

    _currentRecords[studentId] = updated;
    _allRecords[taskId]?[studentId] = updated;
    notifyListeners();
  }

  // Toggle Status for Checkbox mode (Option 0 <-> Option 1)
  Future<void> toggleStudentStatus(int studentId) async {
    if (_currentTask == null) return;
    final curTask = _currentTask!;
    final rec = _currentRecords[studentId];
    final currentStatus = rec?.status ?? curTask.defaultOption;

    final opt1 = curTask.options.isNotEmpty ? curTask.options[0] : 'Present';
    final opt2 = curTask.options.length > 1 ? curTask.options[1] : 'Absent';

    final newStatus = (currentStatus == opt1) ? opt2 : opt1;
    await setStudentStatus(studentId, newStatus);
  }

  // Set Comment for a Student
  Future<void> setStudentComment(int studentId, String comment) async {
    if (_currentTask == null) return;
    final taskId = _currentTask!.id;
    final existing = _currentRecords[studentId];
    final defaultSt = existing?.status ?? _currentTask!.defaultOption;

    await _db.setRecordComment(
      taskId: taskId,
      studentId: studentId,
      comment: comment.trim(),
      defaultStatus: defaultSt,
    );

    final updated = existing != null
        ? existing.copyWith(comment: comment.trim())
        : TaskRecord(
            taskId: taskId,
            studentId: studentId,
            status: defaultSt,
            comment: comment.trim(),
          );

    _currentRecords[studentId] = updated;
    _allRecords[taskId]?[studentId] = updated;
    notifyListeners();
  }

  // Student Management CRUD
  Future<void> addStudent(String name, String usn) async {
    final id = await _db.insertStudent(name, usn);
    final s = Student(id: id, name: name.toUpperCase(), usn: usn.toUpperCase());
    _students.add(s);
    notifyListeners();
  }

  Future<void> updateStudent(int id, String name, String usn) async {
    await _db.updateStudent(id, name, usn);
    final idx = _students.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _students[idx] = _students[idx].copyWith(
        name: name.toUpperCase(),
        usn: usn.toUpperCase(),
      );
    }
    notifyListeners();
  }

  Future<void> deleteStudent(int id) async {
    await _db.deleteStudent(id);
    _students.removeWhere((s) => s.id == id);
    _currentRecords.remove(id);
    for (final map in _allRecords.values) {
      map.remove(id);
    }
    notifyListeners();
  }

  // Search & Filter Setters
  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void setFilterStatus(String filter) {
    _filterStatus = filter;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    _prefs.setSortPreference(sort);
    notifyListeners();
  }

  void setPendingOnly(bool pending) {
    _pendingOnly = pending;
    notifyListeners();
  }

  // Class Info Settings
  Future<void> updateClassInfo(ClassInfo info) async {
    _classInfo = info;
    await _db.saveClassInfo(info);
    notifyListeners();
  }

  // Full Reset to Factory Defaults
  Future<void> resetAllData() async {
    _isLoading = true;
    notifyListeners();
    await _db.resetToFactoryDefaults();
    await loadInitialData();
  }

  // Reload after database restore
  Future<void> reloadAfterRestore() async {
    await loadInitialData();
  }
}
