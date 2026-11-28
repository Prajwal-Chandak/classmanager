class ClassInfo {
  final String institution;
  final String department;
  final String className;
  final String block;
  final String room;

  const ClassInfo({
    this.institution = 'New Horizon College of Engineering',
    this.department = 'Computer Science and Engineering',
    this.className = "III Sem 'D' Sec",
    this.block = 'Block NSCB',
    this.room = 'Room A101',
  });

  ClassInfo copyWith({
    String? institution,
    String? department,
    String? className,
    String? block,
    String? room,
  }) {
    return ClassInfo(
      institution: institution ?? this.institution,
      department: department ?? this.department,
      className: className ?? this.className,
      block: block ?? this.block,
      room: room ?? this.room,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'institution': institution,
      'department': department,
      'class_name': className,
      'block': block,
      'room': room,
    };
  }

  factory ClassInfo.fromMap(Map<String, dynamic> map) {
    return ClassInfo(
      institution: (map['institution'] as String?) ??
          'New Horizon College of Engineering',
      department:
          (map['department'] as String?) ?? 'Computer Science and Engineering',
      className: (map['class_name'] as String?) ?? "III Sem 'D' Sec",
      block: (map['block'] as String?) ?? 'Block NSCB',
      room: (map['room'] as String?) ?? 'Room A101',
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory ClassInfo.fromJson(Map<String, dynamic> json) =>
      ClassInfo.fromMap(json);
}
