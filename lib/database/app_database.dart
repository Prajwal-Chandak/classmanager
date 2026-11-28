import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/student.dart';
import '../models/task_model.dart';
import '../models/task_record.dart';
import '../models/class_info.dart';
import '../models/activity_model.dart';
import '../models/group_model.dart';
import '../models/group_member.dart';
import '../models/custom_column_model.dart';
import '../models/milestone_model.dart';
import '../models/evaluation_model.dart';
import '../models/activity_history_model.dart';
import 'initial_seed.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('class_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Students Table
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        usn TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Tasks Table
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        options TEXT NOT NULL,
        default_index INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 3. Task Records Table (student task status and comments)
    await db.execute('''
      CREATE TABLE task_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        comment TEXT NOT NULL DEFAULT '',
        updated_at TEXT NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        UNIQUE(task_id, student_id)
      )
    ''');

    // Indexes for fast lookups
    await db.execute(
        'CREATE INDEX idx_task_records_task ON task_records(task_id)');
    await db.execute(
        'CREATE INDEX idx_task_records_student ON task_records(student_id)');

    // 4. App Settings Table
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // Groups & Projects System Tables
    await _createGroupTables(db);

    // Initial Seeding
    await _seedInitialData(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createGroupTables(db);
    }
  }

  Future<void> _createGroupTables(Database db) async {
    // 5. Activities Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        subject_name TEXT DEFAULT '',
        subject_code TEXT DEFAULT '',
        category TEXT DEFAULT 'Mini Project',
        description TEXT DEFAULT '',
        faculty_coordinator TEXT DEFAULT '',
        created_date TEXT NOT NULL,
        deadline TEXT DEFAULT '',
        semester TEXT DEFAULT 'III',
        section TEXT DEFAULT 'D',
        preferred_group_size INTEGER DEFAULT 4,
        max_group_size INTEGER DEFAULT 5,
        target_num_groups INTEGER DEFAULT 0,
        color_hex TEXT DEFAULT '#4F46E5',
        icon_name TEXT DEFAULT 'workspaces',
        is_archived INTEGER DEFAULT 0,
        is_pinned INTEGER DEFAULT 0,
        is_locked INTEGER DEFAULT 0,
        allow_multiple_memberships INTEGER DEFAULT 0,
        custom_fields_json TEXT DEFAULT '{}',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 6. Activity Groups Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_groups (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        group_number INTEGER NOT NULL,
        name TEXT NOT NULL,
        project_title TEXT DEFAULT '',
        problem_statement TEXT DEFAULT '',
        faculty_guide TEXT DEFAULT '',
        status TEXT DEFAULT 'Not started',
        leader_student_id INTEGER DEFAULT NULL,
        progress_pct REAL DEFAULT 0.0,
        is_manual_progress INTEGER DEFAULT 0,
        notes TEXT DEFAULT '',
        links_json TEXT DEFAULT '[]',
        attachments_json TEXT DEFAULT '[]',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE,
        FOREIGN KEY (leader_student_id) REFERENCES students (id) ON DELETE SET NULL
      )
    ''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_activity_groups_activity ON activity_groups(activity_id)');

    // 7. Group Members Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS group_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        group_id INTEGER NOT NULL,
        student_id INTEGER NOT NULL,
        is_leader INTEGER DEFAULT 0,
        joined_at TEXT NOT NULL,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE,
        FOREIGN KEY (group_id) REFERENCES activity_groups (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
        UNIQUE(activity_id, student_id, group_id)
      )
    ''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_group_members_group ON group_members(group_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_group_members_student ON group_members(student_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_group_members_activity ON group_members(activity_id)');

    // 8. Custom Columns Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_custom_columns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        data_type TEXT NOT NULL,
        scope TEXT NOT NULL DEFAULT 'group',
        default_value TEXT DEFAULT '',
        is_required INTEGER DEFAULT 0,
        options_json TEXT DEFAULT '[]',
        formula_type TEXT DEFAULT '',
        formula_target_columns_json TEXT DEFAULT '[]',
        display_order INTEGER NOT NULL DEFAULT 0,
        column_width REAL DEFAULT 140.0,
        is_visible INTEGER DEFAULT 1,
        include_in_pdf INTEGER DEFAULT 1,
        is_pinned INTEGER DEFAULT 0,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_custom_columns_activity ON activity_custom_columns(activity_id)');

    // 9. Custom Column Values Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_column_values (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        column_id INTEGER NOT NULL,
        activity_id INTEGER NOT NULL,
        group_id INTEGER NOT NULL,
        student_id INTEGER DEFAULT NULL,
        value TEXT DEFAULT '',
        updated_at TEXT NOT NULL,
        FOREIGN KEY (column_id) REFERENCES activity_custom_columns (id) ON DELETE CASCADE,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE,
        FOREIGN KEY (group_id) REFERENCES activity_groups (id) ON DELETE CASCADE,
        UNIQUE(column_id, group_id, student_id)
      )
    ''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_custom_values_lookup ON custom_column_values(column_id, group_id)');

    // 10. Milestones Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_milestones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        target_date TEXT DEFAULT '',
        display_order INTEGER NOT NULL DEFAULT 0,
        weight REAL DEFAULT 1.0,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    // 11. Group Milestone Status Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS group_milestone_status (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        group_id INTEGER NOT NULL,
        milestone_id INTEGER NOT NULL,
        is_completed INTEGER DEFAULT 0,
        completion_date TEXT DEFAULT '',
        remarks TEXT DEFAULT '',
        FOREIGN KEY (group_id) REFERENCES activity_groups (id) ON DELETE CASCADE,
        FOREIGN KEY (milestone_id) REFERENCES activity_milestones (id) ON DELETE CASCADE,
        UNIQUE(group_id, milestone_id)
      )
    ''');

    // 12. Evaluation Criteria Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_evaluation_criteria (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        max_marks REAL NOT NULL DEFAULT 10.0,
        weight REAL DEFAULT 1.0,
        scope TEXT NOT NULL DEFAULT 'group',
        display_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    // 13. Evaluation Scores Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS evaluation_scores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        criteria_id INTEGER NOT NULL,
        group_id INTEGER NOT NULL,
        student_id INTEGER DEFAULT NULL,
        marks_obtained REAL DEFAULT 0.0,
        remarks TEXT DEFAULT '',
        updated_at TEXT NOT NULL,
        FOREIGN KEY (criteria_id) REFERENCES activity_evaluation_criteria (id) ON DELETE CASCADE,
        FOREIGN KEY (group_id) REFERENCES activity_groups (id) ON DELETE CASCADE,
        UNIQUE(criteria_id, group_id, student_id)
      )
    ''');

    // 14. Activity History Table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS activity_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL,
        action_type TEXT NOT NULL,
        description TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_activity_history ON activity_history(activity_id)');
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();

    // Seed 62 Students
    final initialStudents = InitialSeed.getInitialStudents();
    for (final s in initialStudents) {
      batch.insert('students', s.toMap());
    }

    // Seed Initial Attendance Task
    final initialTask = InitialSeed.getInitialTask();
    batch.insert('tasks', initialTask.toMap());

    // Seed Default Class Info
    final defaultClassInfo = const ClassInfo();
    batch.insert('app_settings', {
      'key': 'class_info',
      'value': jsonEncode(defaultClassInfo.toMap()),
    });

    batch.insert('app_settings', {
      'key': 'current_task_id',
      'value': '1',
    });

    await batch.commit(noResult: true);
  }

  // ================= STUDENT CRUD =================

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'id ASC');
    return maps.map((e) => Student.fromMap(e)).toList();
  }

  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) return Student.fromMap(maps.first);
    return null;
  }

  Future<int> insertStudent(String name, String usn) async {
    final db = await database;
    return await db.insert('students', {
      'name': name.trim().toUpperCase(),
      'usn': usn.trim().toUpperCase(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> updateStudent(int id, String name, String usn) async {
    final db = await database;
    return await db.update(
      'students',
      {
        'name': name.trim().toUpperCase(),
        'usn': usn.trim().toUpperCase(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= TASK CRUD =================

  Future<List<TaskModel>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'date DESC, id DESC');
    return maps.map((e) => TaskModel.fromMap(e)).toList();
  }

  Future<TaskModel?> getTaskById(int id) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) return TaskModel.fromMap(maps.first);
    return null;
  }

  Future<int> insertTask(TaskModel task) async {
    final db = await database;
    final map = task.toMap();
    map.remove('id'); // let SQLite autoincrement
    return await db.insert('tasks', map);
  }

  Future<int> updateTask(TaskModel task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int taskId) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  Future<int> getTaskCount() async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM tasks'));
    return count ?? 0;
  }

  // ================= TASK RECORDS =================

  Future<Map<int, TaskRecord>> getRecordsForTask(int taskId) async {
    final db = await database;
    final maps = await db.query(
      'task_records',
      where: 'task_id = ?',
      whereArgs: [taskId],
    );
    final Map<int, TaskRecord> records = {};
    for (final map in maps) {
      final rec = TaskRecord.fromMap(map);
      records[rec.studentId] = rec;
    }
    return records;
  }

  Future<void> setRecordStatus({
    required int taskId,
    required int studentId,
    required String status,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.rawInsert('''
      INSERT INTO task_records (task_id, student_id, status, comment, updated_at)
      VALUES (?, ?, ?, '', ?)
      ON CONFLICT(task_id, student_id)
      DO UPDATE SET status = ?, updated_at = ?
    ''', [taskId, studentId, status, now, status, now]);
  }

  Future<void> setRecordComment({
    required int taskId,
    required int studentId,
    required String comment,
    String? defaultStatus,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final status = defaultStatus ?? '';
    await db.rawInsert('''
      INSERT INTO task_records (task_id, student_id, status, comment, updated_at)
      VALUES (?, ?, ?, ?, ?)
      ON CONFLICT(task_id, student_id)
      DO UPDATE SET comment = ?, updated_at = ?
    ''', [taskId, studentId, status, comment, now, comment, now]);
  }

  Future<void> resetTaskRecords(int taskId) async {
    final db = await database;
    await db.delete(
      'task_records',
      where: 'task_id = ?',
      whereArgs: [taskId],
    );
  }

  Future<List<Map<String, dynamic>>> getStudentHistory(int studentId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT t.id AS task_id, t.name AS task_name, t.date AS task_date,
             t.type AS task_type, t.options AS task_options, t.default_index,
             r.status, r.comment
      FROM tasks t
      LEFT JOIN task_records r ON t.id = r.task_id AND r.student_id = ?
      ORDER BY t.date DESC, t.id DESC
    ''', [studentId]);
  }

  // ================= SETTINGS & CLASS INFO =================

  Future<ClassInfo> getClassInfo() async {
    final db = await database;
    final maps = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: ['class_info'],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      try {
        final decoded = jsonDecode(maps.first['value'] as String);
        return ClassInfo.fromMap(decoded);
      } catch (_) {}
    }
    return const ClassInfo();
  }

  Future<void> saveClassInfo(ClassInfo info) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {
        'key': 'class_info',
        'value': jsonEncode(info.toMap()),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int?> getCurrentTaskId() async {
    final db = await database;
    final maps = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: ['current_task_id'],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return int.tryParse(maps.first['value'] as String);
    }
    return null;
  }

  Future<void> setCurrentTaskId(int taskId) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {
        'key': 'current_task_id',
        'value': taskId.toString(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ================= GROUPS & ACTIVITIES CRUD =================

  Future<List<ActivityModel>> getAllActivities({bool includeArchived = false}) async {
    final db = await database;
    final maps = await db.query(
      'activities',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'is_pinned DESC, created_date DESC, id DESC',
    );
    return maps.map((e) => ActivityModel.fromMap(e)).toList();
  }

  Future<ActivityModel?> getActivityById(int id) async {
    final db = await database;
    final maps = await db.query(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) return ActivityModel.fromMap(maps.first);
    return null;
  }

  Future<int> insertActivity(ActivityModel activity) async {
    final db = await database;
    final map = activity.toMap();
    map.remove('id');
    final id = await db.insert('activities', map);

    // Record activity history
    await insertActivityHistory(
      activityId: id,
      actionType: 'activity_created',
      description: 'Activity "${activity.name}" created',
    );

    return id;
  }

  Future<int> updateActivity(ActivityModel activity) async {
    final db = await database;
    return await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  Future<int> deleteActivity(int id) async {
    final db = await database;
    return await db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> togglePinActivity(int id, bool isPinned) async {
    final db = await database;
    await db.update(
      'activities',
      {'is_pinned': isPinned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleArchiveActivity(int id, bool isArchived) async {
    final db = await database;
    await db.update(
      'activities',
      {'is_archived': isArchived ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> toggleLockActivity(int id, bool isLocked) async {
    final db = await database;
    await db.update(
      'activities',
      {'is_locked': isLocked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Groups CRUD ---

  Future<List<GroupModel>> getGroupsForActivity(int activityId) async {
    final db = await database;
    final groupMaps = await db.query(
      'activity_groups',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'group_number ASC, id ASC',
    );

    // Fetch all members for this activity with student details
    final memberMaps = await db.rawQuery('''
      SELECT gm.*, s.name as student_name, s.usn as student_usn
      FROM group_members gm
      INNER JOIN students s ON gm.student_id = s.id
      WHERE gm.activity_id = ?
      ORDER BY gm.is_leader DESC, s.name ASC
    ''', [activityId]);

    final Map<int, List<GroupMember>> membersByGroup = {};
    for (final mMap in memberMaps) {
      final member = GroupMember.fromMap(mMap);
      membersByGroup.putIfAbsent(member.groupId, () => []).add(member);
    }

    return groupMaps.map((gMap) {
      final gId = gMap['id'] as int;
      final members = membersByGroup[gId] ?? [];
      return GroupModel.fromMap(gMap, members: members);
    }).toList();
  }

  Future<GroupModel?> getGroupById(int groupId) async {
    final db = await database;
    final maps = await db.query(
      'activity_groups',
      where: 'id = ?',
      whereArgs: [groupId],
      limit: 1,
    );
    if (maps.isEmpty) return null;

    final memberMaps = await db.rawQuery('''
      SELECT gm.*, s.name as student_name, s.usn as student_usn
      FROM group_members gm
      INNER JOIN students s ON gm.student_id = s.id
      WHERE gm.group_id = ?
      ORDER BY gm.is_leader DESC, s.name ASC
    ''', [groupId]);

    final members = memberMaps.map((e) => GroupMember.fromMap(e)).toList();
    return GroupModel.fromMap(maps.first, members: members);
  }

  Future<int> insertGroup(GroupModel group) async {
    final db = await database;
    final map = group.toMap();
    map.remove('id');
    final id = await db.insert('activity_groups', map);

    await insertActivityHistory(
      activityId: group.activityId,
      actionType: 'group_created',
      description: 'Group "${group.name}" created',
    );

    return id;
  }

  Future<int> updateGroup(GroupModel group) async {
    final db = await database;
    return await db.update(
      'activity_groups',
      group.toMap(),
      where: 'id = ?',
      whereArgs: [group.id],
    );
  }

  Future<int> deleteGroup(int groupId, int activityId) async {
    final db = await database;
    return await db.delete(
      'activity_groups',
      where: 'id = ?',
      whereArgs: [groupId],
    );
  }

  // --- Group Members CRUD ---

  Future<int> addStudentToGroup({
    required int activityId,
    required int groupId,
    required int studentId,
    bool isLeader = false,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return await db.insert(
      'group_members',
      {
        'activity_id': activityId,
        'group_id': groupId,
        'student_id': studentId,
        'is_leader': isLeader ? 1 : 0,
        'joined_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeStudentFromGroup({
    required int activityId,
    required int groupId,
    required int studentId,
  }) async {
    final db = await database;
    await db.delete(
      'group_members',
      where: 'activity_id = ? AND group_id = ? AND student_id = ?',
      whereArgs: [activityId, groupId, studentId],
    );
    // If the removed student was the leader, clear leader on the group
    await db.rawUpdate('''
      UPDATE activity_groups 
      SET leader_student_id = NULL 
      WHERE id = ? AND leader_student_id = ?
    ''', [groupId, studentId]);
  }

  Future<void> setGroupLeader({
    required int activityId,
    required int groupId,
    required int studentId,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      // Clear previous leader flag for this group
      await txn.update(
        'group_members',
        {'is_leader': 0},
        where: 'group_id = ?',
        whereArgs: [groupId],
      );

      // Set new leader flag
      await txn.update(
        'group_members',
        {'is_leader': 1},
        where: 'group_id = ? AND student_id = ?',
        whereArgs: [groupId, studentId],
      );

      // Update group record
      await txn.update(
        'activity_groups',
        {'leader_student_id': studentId},
        where: 'id = ?',
        whereArgs: [groupId],
      );
    });
  }

  Future<void> moveStudentBetweenGroups({
    required int activityId,
    required int studentId,
    required int fromGroupId,
    required int toGroupId,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'group_members',
        where: 'activity_id = ? AND group_id = ? AND student_id = ?',
        whereArgs: [activityId, fromGroupId, studentId],
      );

      await txn.insert('group_members', {
        'activity_id': activityId,
        'group_id': toGroupId,
        'student_id': studentId,
        'is_leader': 0,
        'joined_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<void> swapStudentsBetweenGroups({
    required int activityId,
    required int studentAId,
    required int groupAId,
    required int studentBId,
    required int groupBId,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete(
        'group_members',
        where: 'activity_id = ? AND group_id = ? AND student_id = ?',
        whereArgs: [activityId, groupAId, studentAId],
      );
      await txn.delete(
        'group_members',
        where: 'activity_id = ? AND group_id = ? AND student_id = ?',
        whereArgs: [activityId, groupBId, studentBId],
      );

      final now = DateTime.now().toIso8601String();
      await txn.insert('group_members', {
        'activity_id': activityId,
        'group_id': groupBId,
        'student_id': studentAId,
        'is_leader': 0,
        'joined_at': now,
      });
      await txn.insert('group_members', {
        'activity_id': activityId,
        'group_id': groupAId,
        'student_id': studentBId,
        'is_leader': 0,
        'joined_at': now,
      });
    });
  }

  // --- Custom Columns CRUD ---

  Future<List<CustomColumnModel>> getCustomColumnsForActivity(int activityId) async {
    final db = await database;
    final maps = await db.query(
      'activity_custom_columns',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'display_order ASC, id ASC',
    );
    return maps.map((e) => CustomColumnModel.fromMap(e)).toList();
  }

  Future<int> insertCustomColumn(CustomColumnModel column) async {
    final db = await database;
    final map = column.toMap();
    map.remove('id');
    return await db.insert('activity_custom_columns', map);
  }

  Future<int> updateCustomColumn(CustomColumnModel column) async {
    final db = await database;
    return await db.update(
      'activity_custom_columns',
      column.toMap(),
      where: 'id = ?',
      whereArgs: [column.id],
    );
  }

  Future<int> deleteCustomColumn(int columnId) async {
    final db = await database;
    return await db.delete(
      'activity_custom_columns',
      where: 'id = ?',
      whereArgs: [columnId],
    );
  }

  Future<Map<String, String>> getCustomColumnValuesForActivity(int activityId) async {
    final db = await database;
    final maps = await db.query(
      'custom_column_values',
      where: 'activity_id = ?',
      whereArgs: [activityId],
    );
    final Map<String, String> values = {};
    for (final map in maps) {
      final colId = map['column_id'];
      final gId = map['group_id'];
      final sId = map['student_id'];
      final key = sId != null ? '$colId-$gId-$sId' : '$colId-$gId';
      values[key] = (map['value'] as String?) ?? '';
    }
    return values;
  }

  Future<void> setCustomColumnValue({
    required int columnId,
    required int activityId,
    required int groupId,
    int? studentId,
    required String value,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.rawInsert('''
      INSERT INTO custom_column_values (column_id, activity_id, group_id, student_id, value, updated_at)
      VALUES (?, ?, ?, ?, ?, ?)
      ON CONFLICT(column_id, group_id, student_id)
      DO UPDATE SET value = ?, updated_at = ?
    ''', [columnId, activityId, groupId, studentId, value, now, value, now]);
  }

  // --- Milestones CRUD ---

  Future<List<ActivityMilestone>> getMilestonesForActivity(int activityId) async {
    final db = await database;
    final maps = await db.query(
      'activity_milestones',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'display_order ASC, id ASC',
    );
    return maps.map((e) => ActivityMilestone.fromMap(e)).toList();
  }

  Future<int> insertMilestone(ActivityMilestone milestone) async {
    final db = await database;
    final map = milestone.toMap();
    map.remove('id');
    return await db.insert('activity_milestones', map);
  }

  Future<int> updateMilestone(ActivityMilestone milestone) async {
    final db = await database;
    return await db.update(
      'activity_milestones',
      milestone.toMap(),
      where: 'id = ?',
      whereArgs: [milestone.id],
    );
  }

  Future<int> deleteMilestone(int milestoneId) async {
    final db = await database;
    return await db.delete(
      'activity_milestones',
      where: 'id = ?',
      whereArgs: [milestoneId],
    );
  }

  Future<Map<String, GroupMilestoneStatus>> getMilestoneStatusesForActivity(int activityId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT gms.* 
      FROM group_milestone_status gms
      INNER JOIN activity_groups ag ON gms.group_id = ag.id
      WHERE ag.activity_id = ?
    ''', [activityId]);

    final Map<String, GroupMilestoneStatus> statuses = {};
    for (final map in maps) {
      final status = GroupMilestoneStatus.fromMap(map);
      statuses['${status.groupId}-${status.milestoneId}'] = status;
    }
    return statuses;
  }

  Future<void> setGroupMilestoneStatus({
    required int groupId,
    required int milestoneId,
    required bool isCompleted,
    String? remarks,
  }) async {
    final db = await database;
    final now = isCompleted ? DateTime.now().toIso8601String() : '';
    await db.rawInsert('''
      INSERT INTO group_milestone_status (group_id, milestone_id, is_completed, completion_date, remarks)
      VALUES (?, ?, ?, ?, ?)
      ON CONFLICT(group_id, milestone_id)
      DO UPDATE SET is_completed = ?, completion_date = ?, remarks = ?
    ''', [
      groupId,
      milestoneId,
      isCompleted ? 1 : 0,
      now,
      remarks ?? '',
      isCompleted ? 1 : 0,
      now,
      remarks ?? ''
    ]);
  }

  // --- Evaluation Criteria & Scores CRUD ---

  Future<List<ActivityEvaluationCriteria>> getEvaluationCriteria(int activityId) async {
    final db = await database;
    final maps = await db.query(
      'activity_evaluation_criteria',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'display_order ASC, id ASC',
    );
    return maps.map((e) => ActivityEvaluationCriteria.fromMap(e)).toList();
  }

  Future<int> insertEvaluationCriteria(ActivityEvaluationCriteria criteria) async {
    final db = await database;
    final map = criteria.toMap();
    map.remove('id');
    return await db.insert('activity_evaluation_criteria', map);
  }

  Future<int> updateEvaluationCriteria(ActivityEvaluationCriteria criteria) async {
    final db = await database;
    return await db.update(
      'activity_evaluation_criteria',
      criteria.toMap(),
      where: 'id = ?',
      whereArgs: [criteria.id],
    );
  }

  Future<int> deleteEvaluationCriteria(int criteriaId) async {
    final db = await database;
    return await db.delete(
      'activity_evaluation_criteria',
      where: 'id = ?',
      whereArgs: [criteriaId],
    );
  }

  Future<Map<String, EvaluationScore>> getEvaluationScoresForActivity(int activityId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT es.* 
      FROM evaluation_scores es
      INNER JOIN activity_groups ag ON es.group_id = ag.id
      WHERE ag.activity_id = ?
    ''', [activityId]);

    final Map<String, EvaluationScore> scores = {};
    for (final map in maps) {
      final score = EvaluationScore.fromMap(map);
      final key = score.studentId != null
          ? '${score.criteriaId}-${score.groupId}-${score.studentId}'
          : '${score.criteriaId}-${score.groupId}';
      scores[key] = score;
    }
    return scores;
  }

  Future<void> setEvaluationScore({
    required int criteriaId,
    required int groupId,
    int? studentId,
    required double marks,
    String? remarks,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    await db.rawInsert('''
      INSERT INTO evaluation_scores (criteria_id, group_id, student_id, marks_obtained, remarks, updated_at)
      VALUES (?, ?, ?, ?, ?, ?)
      ON CONFLICT(criteria_id, group_id, student_id)
      DO UPDATE SET marks_obtained = ?, remarks = ?, updated_at = ?
    ''', [
      criteriaId,
      groupId,
      studentId,
      marks,
      remarks ?? '',
      now,
      marks,
      remarks ?? '',
      now,
    ]);
  }

  // --- Activity History ---

  Future<List<ActivityHistoryModel>> getActivityHistory(int activityId) async {
    final db = await database;
    final maps = await db.query(
      'activity_history',
      where: 'activity_id = ?',
      whereArgs: [activityId],
      orderBy: 'id DESC',
      limit: 50,
    );
    return maps.map((e) => ActivityHistoryModel.fromMap(e)).toList();
  }

  Future<int> insertActivityHistory({
    required int activityId,
    required String actionType,
    required String description,
  }) async {
    final db = await database;
    return await db.insert('activity_history', {
      'activity_id': activityId,
      'action_type': actionType,
      'description': description,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // ================= BACKUP & RESTORE =================

  Future<Map<String, dynamic>> exportDatabaseAsJson() async {
    final db = await database;
    final students = await db.query('students');
    final tasks = await db.query('tasks');
    final records = await db.query('task_records');
    final settings = await db.query('app_settings');

    // Group management tables
    final activities = await db.query('activities');
    final activityGroups = await db.query('activity_groups');
    final groupMembers = await db.query('group_members');
    final customColumns = await db.query('activity_custom_columns');
    final columnValues = await db.query('custom_column_values');
    final milestones = await db.query('activity_milestones');
    final milestoneStatus = await db.query('group_milestone_status');
    final evalCriteria = await db.query('activity_evaluation_criteria');
    final evalScores = await db.query('evaluation_scores');
    final history = await db.query('activity_history');

    return {
      'version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'students': students,
      'tasks': tasks,
      'task_records': records,
      'app_settings': settings,
      'activities': activities,
      'activity_groups': activityGroups,
      'group_members': groupMembers,
      'activity_custom_columns': customColumns,
      'custom_column_values': columnValues,
      'activity_milestones': milestones,
      'group_milestone_status': milestoneStatus,
      'activity_evaluation_criteria': evalCriteria,
      'evaluation_scores': evalScores,
      'activity_history': history,
    };
  }

  Future<void> importDatabaseFromJson(Map<String, dynamic> data) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('evaluation_scores');
      await txn.delete('activity_evaluation_criteria');
      await txn.delete('group_milestone_status');
      await txn.delete('activity_milestones');
      await txn.delete('custom_column_values');
      await txn.delete('activity_custom_columns');
      await txn.delete('group_members');
      await txn.delete('activity_groups');
      await txn.delete('activity_history');
      await txn.delete('activities');

      await txn.delete('task_records');
      await txn.delete('tasks');
      await txn.delete('students');
      await txn.delete('app_settings');

      Future<void> insertTableData(String key, String table) async {
        if (data[key] is List) {
          for (final item in (data[key] as List)) {
            if (item is Map<String, dynamic>) {
              await txn.insert(table, item);
            }
          }
        }
      }

      await insertTableData('students', 'students');
      await insertTableData('tasks', 'tasks');
      await insertTableData('task_records', 'task_records');
      await insertTableData('app_settings', 'app_settings');

      await insertTableData('activities', 'activities');
      await insertTableData('activity_groups', 'activity_groups');
      await insertTableData('group_members', 'group_members');
      await insertTableData('activity_custom_columns', 'activity_custom_columns');
      await insertTableData('custom_column_values', 'custom_column_values');
      await insertTableData('activity_milestones', 'activity_milestones');
      await insertTableData('group_milestone_status', 'group_milestone_status');
      await insertTableData('activity_evaluation_criteria', 'activity_evaluation_criteria');
      await insertTableData('evaluation_scores', 'evaluation_scores');
      await insertTableData('activity_history', 'activity_history');
    });
  }

  Future<void> resetToFactoryDefaults() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('evaluation_scores');
      await txn.delete('activity_evaluation_criteria');
      await txn.delete('group_milestone_status');
      await txn.delete('activity_milestones');
      await txn.delete('custom_column_values');
      await txn.delete('activity_custom_columns');
      await txn.delete('group_members');
      await txn.delete('activity_groups');
      await txn.delete('activity_history');
      await txn.delete('activities');

      await txn.delete('task_records');
      await txn.delete('tasks');
      await txn.delete('students');
      await txn.delete('app_settings');
    });
    await _seedInitialData(db);
  }
}
