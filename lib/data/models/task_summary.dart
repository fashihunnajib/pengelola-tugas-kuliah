import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';

class TaskSummary {
  const TaskSummary({
    this.total = 0,
    this.completed = 0,
    this.pending = 0,
    this.overdue = 0,
  });

  final int total;
  final int completed;
  final int pending;
  final int overdue;

  factory TaskSummary.fromTasks(List<TaskItem> tasks, [DateTime? now]) {
    final completed = tasks.where((t) => t.status == TaskStatus.done).length;
    final overdue = tasks.where((t) => t.isOverdue(now)).length;
    return TaskSummary(
      total: tasks.length,
      completed: completed,
      pending: tasks.length - completed,
      overdue: overdue,
    );
  }
}
