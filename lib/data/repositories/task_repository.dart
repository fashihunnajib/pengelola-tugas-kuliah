import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';

abstract class TaskRepository {
  Future<List<TaskItem>> getAll({
    int? courseId,
    TaskStatus? status,
    String query = '',
  });
  Future<int> insert(TaskItem task);
  Future<int> update(TaskItem task);
  Future<void> delete(int id);
}
