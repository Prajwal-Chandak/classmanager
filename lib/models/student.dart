class Student {
  final int id;
  final String name;
  final String usn;
  final String? createdAt;

  const Student({
    required this.id,
    required this.name,
    required this.usn,
    this.createdAt,
  });

  Student copyWith({
    int? id,
    String? name,
    String? usn,
    String? createdAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      usn: usn ?? this.usn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'usn': usn,
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int,
      name: (map['name'] as String).trim(),
      usn: (map['usn'] as String).trim(),
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory Student.fromJson(Map<String, dynamic> json) => Student.fromMap(json);

  @override
  String toString() => 'Student(id: $id, name: $name, usn: $usn)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Student &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          usn == other.usn;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ usn.hashCode;
}
