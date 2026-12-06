import 'package:pengelola_tugas_kuliah/data/database/database_helper.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/course_repository.dart';

class SqliteCourseRepository implements CourseRepository {
  SqliteCourseRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<List<Course>> getAll({String query = ''}) async {
    final db = await _dbHelper.database;
    final trimmed = query.trim().toLowerCase();
    final rows = await db.rawQuery('''
      SELECT c.*, COUNT(t.id) AS task_count
      FROM courses c
      LEFT JOIN tasks t ON t.course_id = c.id
      ${trimmed.isNotEmpty ? 'WHERE LOWER(c.name) LIKE ? OR LOWER(c.code) LIKE ?' : ''}
      GROUP BY c.id
      ORDER BY c.name ASC
    ''', trimmed.isNotEmpty ? ['%$trimmed%', '%$trimmed%'] : null);

    return rows.map(Course.fromMap).toList();
  }

  @override
  Future<int> insert(Course course) async {
    final db = await _dbHelper.database;
    return db.insert('courses', course.toMap());
  }

  @override
  Future<int> update(Course course) async {
    final db = await _dbHelper.database;
    return db.update(
      'courses',
      course.toMap(),
      where: 'id = ?',
      whereArgs: [course.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    // Cek relasi agar pesan error mudah dipahami pengguna.
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM tasks WHERE course_id = ?',
      [id],
    );
    final taskCount = (countResult.first['total'] as int?) ?? 0;
    if (taskCount > 0) {
      throw CourseInUseException(
        'Mata kuliah tidak dapat dihapus karena masih memiliki $taskCount tugas.',
      );
    }

    await db.delete('courses', where: 'id = ?', whereArgs: [id]);
  }
}
