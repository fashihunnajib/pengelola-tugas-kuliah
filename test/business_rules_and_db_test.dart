import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';
import 'package:pengelola_tugas_kuliah/data/database/database_helper.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/course_repository.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/sqlite_course_repository.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/sqlite_task_repository.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  group('Aturan bisnis tugas terlambat (isOverdue)', () {
    final now = DateTime(2026, 12, 10, 12, 0);

    test('bernilai true jika melewati tenggat dan belum selesai', () {
      final task = TaskItem(
        courseId: 1,
        title: 'Laporan Praktikum 4',
        deadline: DateTime(2026, 12, 9, 23, 59),
        status: TaskStatus.todo,
      );

      expect(task.isOverdue(now), isTrue);
    });

    test('bernilai false jika melewati tenggat tetapi sudah selesai', () {
      final task = TaskItem(
        courseId: 1,
        title: 'Quiz Basis Data',
        deadline: DateTime(2026, 12, 8, 10, 0),
        status: TaskStatus.done,
      );

      expect(task.isOverdue(now), isFalse);
    });
  });

  group('Integritas relasi SQLite (FOREIGN KEY ON DELETE RESTRICT)', () {
    late DatabaseHelper dbHelper;
    late SqliteCourseRepository courseRepo;
    late SqliteTaskRepository taskRepo;

    setUp(() {
      dbHelper = DatabaseHelper.forTest(inMemoryDatabasePath);
      courseRepo = SqliteCourseRepository(dbHelper);
      taskRepo = SqliteTaskRepository(dbHelper);
    });

    tearDown(() async => dbHelper.close());

    test('menolak hapus mata kuliah yang masih memiliki tugas', () async {
      final courseId = await courseRepo.insert(
        const Course(code: 'TRPL301', name: 'Pemrograman Bergerak'),
      );
      await taskRepo.insert(
        TaskItem(
          courseId: courseId,
          title: 'Proyek UAS Flutter',
          deadline: DateTime(2026, 12, 20, 23, 59),
        ),
      );

      await expectLater(
        courseRepo.delete(courseId),
        throwsA(isA<CourseInUseException>()),
      );
    });
  });
}
