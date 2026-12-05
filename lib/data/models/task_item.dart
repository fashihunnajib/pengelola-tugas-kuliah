enum TaskStatus {
  todo('todo', 'Belum Dikerjakan'),
  inProgress('in_progress', 'Dikerjakan'),
  done('done', 'Selesai');

  const TaskStatus(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static TaskStatus fromDb(String value) {
    return TaskStatus.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => TaskStatus.todo,
    );
  }
}

class TaskItem {
  const TaskItem({
    this.id,
    required this.courseId,
    this.courseName,
    required this.title,
    this.description = '',
    required this.deadline,
    this.status = TaskStatus.todo,
  });

  final int? id;
  final int courseId;
  final String? courseName;
  final String title;
  final String description;
  final DateTime deadline;
  final TaskStatus status;

  /// Aturan bisnis Opsi B: melewati tenggat dan belum selesai.
  bool isOverdue([DateTime? now]) {
    if (status == TaskStatus.done) return false;
    return deadline.isBefore(now ?? DateTime.now());
  }

  TaskItem copyWith({
    int? id,
    int? courseId,
    String? courseName,
    String? title,
    String? description,
    DateTime? deadline,
    TaskStatus? status,
  }) {
    return TaskItem(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'title': title.trim(),
      'description': description.trim(),
      'deadline': deadline.toIso8601String(),
      'status': status.dbValue,
    };
  }

  factory TaskItem.fromMap(Map<String, Object?> map) {
    return TaskItem(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      courseName: map['course_name'] as String?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      status: TaskStatus.fromDb(map['status'] as String),
    );
  }
}
