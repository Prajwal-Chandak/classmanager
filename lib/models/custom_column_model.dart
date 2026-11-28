import 'dart:convert';

class CustomColumnModel {
  final int id;
  final int activityId;
  final String name;
  final String dataType; // 'text', 'long_text', 'number', 'decimal', 'date', 'checkbox', 'dropdown', 'status', 'percentage', 'rating', 'marks', 'url', 'faculty', 'student', 'formula'
  final String scope; // 'group' or 'student'
  final String defaultValue;
  final bool isRequired;
  final List<String> options;
  final String formulaType; // 'sum', 'avg', 'min', 'max', 'count'
  final List<int> formulaTargetColumns;
  final int displayOrder;
  final double columnWidth;
  final bool isVisible;
  final bool includeInPdf;
  final bool isPinned;

  const CustomColumnModel({
    required this.id,
    required this.activityId,
    required this.name,
    this.dataType = 'text',
    this.scope = 'group',
    this.defaultValue = '',
    this.isRequired = false,
    this.options = const [],
    this.formulaType = '',
    this.formulaTargetColumns = const [],
    this.displayOrder = 0,
    this.columnWidth = 140.0,
    this.isVisible = true,
    this.includeInPdf = true,
    this.isPinned = false,
  });

  static const List<String> supportedTypes = [
    'text',
    'long_text',
    'number',
    'decimal',
    'date',
    'checkbox',
    'dropdown',
    'status',
    'percentage',
    'rating',
    'marks',
    'url',
    'faculty',
    'student',
    'formula',
  ];

  static const List<String> presetColumnNames = [
    'Project Title',
    'Project Domain',
    'Problem Statement',
    'Project Guide',
    'Faculty Approval',
    'Abstract Submission',
    'Review 1 Marks',
    'Review 2 Marks',
    'Final Marks',
    'Presentation Date',
    'Report Submitted',
    'Project Status',
    'Remarks',
    'GitHub Repository',
    'Project Demo Link',
  ];

  CustomColumnModel copyWith({
    int? id,
    int? activityId,
    String? name,
    String? dataType,
    String? scope,
    String? defaultValue,
    bool? isRequired,
    List<String>? options,
    String? formulaType,
    List<int>? formulaTargetColumns,
    int? displayOrder,
    double? columnWidth,
    bool? isVisible,
    bool? includeInPdf,
    bool? isPinned,
  }) {
    return CustomColumnModel(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      name: name ?? this.name,
      dataType: dataType ?? this.dataType,
      scope: scope ?? this.scope,
      defaultValue: defaultValue ?? this.defaultValue,
      isRequired: isRequired ?? this.isRequired,
      options: options ?? this.options,
      formulaType: formulaType ?? this.formulaType,
      formulaTargetColumns: formulaTargetColumns ?? this.formulaTargetColumns,
      displayOrder: displayOrder ?? this.displayOrder,
      columnWidth: columnWidth ?? this.columnWidth,
      isVisible: isVisible ?? this.isVisible,
      includeInPdf: includeInPdf ?? this.includeInPdf,
      isPinned: isPinned ?? this.isPinned,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'activity_id': activityId,
      'name': name,
      'data_type': dataType,
      'scope': scope,
      'default_value': defaultValue,
      'is_required': isRequired ? 1 : 0,
      'options_json': jsonEncode(options),
      'formula_type': formulaType,
      'formula_target_columns_json': jsonEncode(formulaTargetColumns),
      'display_order': displayOrder,
      'column_width': columnWidth,
      'is_visible': isVisible ? 1 : 0,
      'include_in_pdf': includeInPdf ? 1 : 0,
      'is_pinned': isPinned ? 1 : 0,
    };
  }

  factory CustomColumnModel.fromMap(Map<String, dynamic> map) {
    List<String> parsedOptions = [];
    if (map['options_json'] is String) {
      try {
        final decoded = jsonDecode(map['options_json'] as String);
        if (decoded is List) {
          parsedOptions = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }

    List<int> parsedFormulaTargets = [];
    if (map['formula_target_columns_json'] is String) {
      try {
        final decoded = jsonDecode(map['formula_target_columns_json'] as String);
        if (decoded is List) {
          parsedFormulaTargets =
              decoded.map((e) => int.tryParse(e.toString()) ?? 0).toList();
        }
      } catch (_) {}
    }

    return CustomColumnModel(
      id: map['id'] as int,
      activityId: map['activity_id'] as int,
      name: map['name'] as String,
      dataType: (map['data_type'] as String?) ?? 'text',
      scope: (map['scope'] as String?) ?? 'group',
      defaultValue: (map['default_value'] as String?) ?? '',
      isRequired: (map['is_required'] as int?) == 1,
      options: parsedOptions,
      formulaType: (map['formula_type'] as String?) ?? '',
      formulaTargetColumns: parsedFormulaTargets,
      displayOrder: (map['display_order'] as int?) ?? 0,
      columnWidth: (map['column_width'] as num?)?.toDouble() ?? 140.0,
      isVisible: (map['is_visible'] as int?) != 0,
      includeInPdf: (map['include_in_pdf'] as int?) != 0,
      isPinned: (map['is_pinned'] as int?) == 1,
    );
  }
}

class CustomColumnValue {
  final int id;
  final int columnId;
  final int activityId;
  final int groupId;
  final int? studentId;
  final String value;
  final String updatedAt;

  const CustomColumnValue({
    required this.id,
    required this.columnId,
    required this.activityId,
    required this.groupId,
    this.studentId,
    required this.value,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id > 0) 'id': id,
      'column_id': columnId,
      'activity_id': activityId,
      'group_id': groupId,
      'student_id': studentId,
      'value': value,
      'updated_at': updatedAt,
    };
  }

  factory CustomColumnValue.fromMap(Map<String, dynamic> map) {
    return CustomColumnValue(
      id: map['id'] as int,
      columnId: map['column_id'] as int,
      activityId: map['activity_id'] as int,
      groupId: map['group_id'] as int,
      studentId: map['student_id'] as int?,
      value: (map['value'] as String?) ?? '',
      updatedAt: (map['updated_at'] as String?) ?? '',
    );
  }
}
