import 'package:pengelola_tugas_kuliah/data/database/database_helper.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/task_repository.dart';

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<TaskItem>> getAll({
    int? courseId,
    TaskStatus? status,
    String query = '',
  }) async {
    final db = await _dbHelper.database;
    final conditions = <String>[];
    final args = <Object?>[];

    if (courseId != null) {
      conditions.add('t.course_id = ?');
      args.add(courseId);
    }
    if (status != null) {
      conditions.add('t.status = ?');
      args.add(status.dbValue);
    }

    final trimmed = query.trim().toLowerCase();
    if (trimmed.isNotEmpty) {
      conditions.add('(LOWER(t.title) LIKE ? OR LOWER(c.name) LIKE ?)');
      args.addAll(['%$trimmed%', '%$trimmed%']);
    }

    final whereSql =
        conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';

    final rows = await db.rawQuery('''
      SELECT t.*, c.name AS course_name
      FROM tasks t
      INNER JOIN courses c ON c.id = t.course_id
      $whereSql
      ORDER BY t.deadline ASC
    ''', args);

    return rows.map(TaskItem.fromMap).toList();
  }

  @override
  Future<int> insert(TaskItem task) async {
    final db = await _dbHelper.database;
    return db.insert('tasks', task.toMap());
  }

  @override
  Future<int> update(TaskItem task) async {
    final db = await _dbHelper.database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
