class Course {
  const Course({
    this.id,
    required this.code,
    required this.name,
    this.lecturer = '',
    this.colorValue = 0xFF2563EB,
    this.taskCount = 0,
  });

  final int? id;
  final String code;
  final String name;
  final String lecturer;
  final int colorValue;
  final int taskCount;

  Course copyWith({
    int? id,
    String? code,
    String? name,
    String? lecturer,
    int? colorValue,
    int? taskCount,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      lecturer: lecturer ?? this.lecturer,
      colorValue: colorValue ?? this.colorValue,
      taskCount: taskCount ?? this.taskCount,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code.trim(),
      'name': name.trim(),
      'lecturer': lecturer.trim(),
      'color_value': colorValue,
    };
  }

  factory Course.fromMap(Map<String, Object?> map) {
    return Course(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      lecturer: (map['lecturer'] as String?) ?? '',
      colorValue: (map['color_value'] as int?) ?? 0xFF2563EB,
      taskCount: (map['task_count'] as int?) ?? 0,
    );
  }
}
