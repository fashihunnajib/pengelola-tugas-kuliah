import 'package:pengelola_tugas_kuliah/data/models/course.dart';

class CourseInUseException implements Exception {
  const CourseInUseException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract class CourseRepository {
  Future<List<Course>> getAll({String query = ''});
  Future<int> insert(Course course);
  Future<int> update(Course course);
  Future<void> delete(int id);
}
