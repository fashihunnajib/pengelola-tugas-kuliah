import 'package:flutter/foundation.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/course_repository.dart';

class CourseViewModel extends ChangeNotifier {
  CourseViewModel(this._repository);

  final CourseRepository _repository;

  ViewState _state = ViewState.initial;
  List<Course> _courses = [];
  String _searchQuery = '';
  String? _errorMessage;

  ViewState get state => _state;
  List<Course> get courses => _courses;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;

  /// True jika pengguna sedang mencari. Dipakai UI agar pesan "kosong"
  /// berbeda antara belum ada data dan hasil pencarian tidak ditemukan.
  bool get isSearching => _searchQuery.trim().isNotEmpty;

  Future<void> loadCourses() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _courses = await _repository.getAll(query: _searchQuery);
      _state = _courses.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat mata kuliah: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<void> setSearchQuery(String value) async {
    _searchQuery = value;
    await loadCourses();
  }

  /// Mengembalikan null jika berhasil, atau pesan error jika gagal.
  Future<String?> saveCourse(Course course) async {
    try {
      if (course.id == null) {
        await _repository.insert(course);
      } else {
        await _repository.update(course);
      }
      await loadCourses();
      return null;
    } catch (e) {
      if (e.toString().contains('UNIQUE')) {
        return 'Kode mata kuliah "${course.code}" sudah terdaftar.';
      }
      return 'Gagal menyimpan mata kuliah: $e';
    }
  }

  /// Mengembalikan null jika berhasil, atau pesan error jika gagal.
  Future<String?> deleteCourse(int id) async {
    try {
      await _repository.delete(id);
      await loadCourses();
      return null;
    } on CourseInUseException catch (e) {
      return e.message;
    } catch (e) {
      return 'Gagal menghapus mata kuliah: $e';
    }
  }
}