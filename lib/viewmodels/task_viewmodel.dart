import 'package:flutter/foundation.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_summary.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  TaskViewModel(this._repository);
  final TaskRepository _repository;

  ViewState _state = ViewState.initial;
  List<TaskItem> _allTasks = [];
  List<TaskItem> _tasks = [];
  TaskSummary _summary = const TaskSummary();

  int? _selectedCourseId;
  TaskStatus? _selectedStatus;
  bool _onlyOverdue = false;
  String _searchQuery = '';
  String? _errorMessage;

  ViewState get state => _state;
  List<TaskItem> get tasks => _tasks;
  List<TaskItem> get allTasks => _allTasks;
  TaskSummary get summary => _summary;
  int? get selectedCourseId => _selectedCourseId;
  TaskStatus? get selectedStatus => _selectedStatus;
  bool get onlyOverdue => _onlyOverdue;
  String? get errorMessage => _errorMessage;

  List<TaskItem> get priorityTasks {
    return _allTasks
        .where((t) => t.status != TaskStatus.done)
        .take(5)
        .toList();
  }

  Future<void> loadTasks() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _allTasks = await _repository.getAll();
      _summary = TaskSummary.fromTasks(_allTasks);

      final filtered = await _repository.getAll(
        courseId: _selectedCourseId,
        status: _selectedStatus,
        query: _searchQuery,
      );

      _tasks = _onlyOverdue
          ? filtered.where((t) => t.isOverdue()).toList()
          : filtered;

      _state = _tasks.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar tugas: $e';
      _state = ViewState.error;
    }
    notifyListeners();
  }

  Future<void> setCourseFilter(int? courseId) async {
    _selectedCourseId = courseId;
    await loadTasks();
  }

  Future<void> setStatusFilter(TaskStatus? status) async {
    _selectedStatus = status;
    _onlyOverdue = false;
    await loadTasks();
  }

  Future<void> setOverdueOnly(bool value) async {
    _onlyOverdue = value;
    if (value) _selectedStatus = null;
    await loadTasks();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await loadTasks();
  }

  Future<void> resetFilters() async {
    _selectedCourseId = null;
    _selectedStatus = null;
    _onlyOverdue = false;
    _searchQuery = '';
    await loadTasks();
  }

  Future<String?> saveTask(TaskItem task) async {
    try {
      if (task.id == null) {
        await _repository.insert(task);
      } else {
        await _repository.update(task);
      }
      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal menyimpan tugas: $e';
    }
  }

  Future<String?> toggleDone(TaskItem task) async {
    final nextStatus =
    task.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done;
    return saveTask(task.copyWith(status: nextStatus));
  }

  Future<String?> deleteTask(int id) async {
    try {
      await _repository.delete(id);
      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal menghapus tugas: $e';
    }
  }
}
