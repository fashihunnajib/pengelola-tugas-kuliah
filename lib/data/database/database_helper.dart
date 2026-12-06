import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._({this.customPath});

  static final DatabaseHelper instance = DatabaseHelper._();

  /// Konstruktor khusus unit test agar bisa memakai inMemoryDatabasePath.
  factory DatabaseHelper.forTest(String path) =>
      DatabaseHelper._(customPath: path);

  final String? customPath;
  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath =
        customPath ?? p.join(await getDatabasesPath(), 'tugas_kuliah.db');

    return openDatabase(
      dbPath,
      version: 1,
      onConfigure: (db) async {
        // Wajib diaktifkan di SQLite agar FOREIGN KEY & RESTRICT ditegakkan.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL UNIQUE,
            name TEXT NOT NULL,
            lecturer TEXT NOT NULL DEFAULT '',
            color_value INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            deadline TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'todo',
            FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE RESTRICT
          )
        ''');

        await db.execute(
          'CREATE INDEX idx_tasks_course_id ON tasks(course_id)',
        );
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
