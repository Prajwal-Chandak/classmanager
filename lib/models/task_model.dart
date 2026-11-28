import 'dart:convert';

class TaskPreset {
  final String name;
  final List<String> options;
  final int defaultIndex;
  final String type; // 'check' or 'select'

  const TaskPreset({
    required this.name,
    required this.options,
    required this.defaultIndex,
    required this.type,
  });
}

class TaskModel {
  final int id;
  final String name;
  final String date; // YYYY-MM-DD
  final String type; // 'check' (2 states) or 'select' (dropdown)
  final List<String> options;
  final int defaultIndex;
  final String? createdAt;

  const TaskModel({
    required this.id,
    required this.name,
    required this.date,
    required this.type,
    required this.options,
    required this.defaultIndex,
    this.createdAt,
  });

  static const List<TaskPreset> presets = [
    TaskPreset(
      name: 'Attendance',
      options: ['Present', 'Absent'],
      defaultIndex: 0,
      type: 'check',
    ),
    TaskPreset(
      name: 'Assignment',
      options: ['Submitted', 'Not submitted'],
      defaultIndex: 1,
      type: 'check',
    ),
    TaskPreset(
      name: 'Fees',
      options: ['Paid', 'Pending'],
      defaultIndex: 1,
      type: 'check',
    ),
    TaskPreset(
      name: 'Submission',
      options: ['Submitted', 'Late', 'Not submitted'],
      defaultIndex: 2,
      type: 'select',
    ),
    TaskPreset(
      name: 'Form / Permission',
      options: ['Received', 'Pending'],
      defaultIndex: 1,
      type: 'check',
    ),
  ];

  static const List<String> quickComments = [
    'On duty',
    'Sick leave',
    'Late',
    'Permission',
    'Medical',
    'Will submit later',
  ];

  String get defaultOption =>
      (defaultIndex >= 0 && defaultIndex < options.length)
          ? options[defaultIndex]
          : (options.isNotEmpty ? options.first : '');

  TaskModel copyWith({
    int? id,
    String? name,
    String? date,
    String? type,
    List<String>? options,
    int? defaultIndex,
    String? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      type: type ?? this.type,
      options: options ?? this.options,
      defaultIndex: defaultIndex ?? this.defaultIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'type': type,
      'options': jsonEncode(options),
      'default_index': defaultIndex,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    List<String> parsedOptions = [];
    final rawOptions = map['options'];
    if (rawOptions is String) {
      try {
        final decoded = jsonDecode(rawOptions);
        if (decoded is List) {
          parsedOptions = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        parsedOptions = rawOptions.split(',').map((e) => e.trim()).toList();
      }
    } else if (rawOptions is List) {
      parsedOptions = rawOptions.map((e) => e.toString()).toList();
    }

    if (parsedOptions.isEmpty) {
      parsedOptions = ['Completed', 'Pending'];
    }

    return TaskModel(
      id: map['id'] as int,
      name: map['name'] as String,
      date: map['date'] as String,
      type: (map['type'] as String?) ?? 'check',
      options: parsedOptions,
      defaultIndex: (map['default_index'] as int?) ?? 0,
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      TaskModel.fromMap(json);
}
