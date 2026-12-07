import 'package:flutter/foundation.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_summary.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/task_repository.dart';

class TaskViewModel extends ChangeNotifier {
  TaskViewModel(this._repository);

  final TaskRepository _repository;

  ViewState _state = ViewState.initial;
  List<TaskItem> _tasks = [];
  TaskSummary _summary = const TaskSummary();

  int? _selectedCourseId;
  TaskStatus? _selectedStatus;
  String _searchQuery = '';
  bool _onlyOverdue = false;
  String? _errorMessage;

  ViewState get state => _state;
  List<TaskItem> get tasks => _tasks;
  TaskSummary get summary => _summary;

  int? get selectedCourseId => _selectedCourseId;
  TaskStatus? get selectedStatus => _selectedStatus;
  String get searchQuery => _searchQuery;
  bool get onlyOverdue => _onlyOverdue;
  String? get errorMessage => _errorMessage;

  List<TaskItem> get priorityTasks {
    final now = DateTime.now();

    return _tasks.where((task) {
      if (task.isOverdue(now)) return true;
      return task.deadline.isBefore(now.add(const Duration(days: 2))) &&
          task.status != TaskStatus.done;
    }).toList();
  }

  Future<void> loadTasks() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getAll(
        courseId: _selectedCourseId,
        status: _selectedStatus,
        query: _searchQuery,
      );

      final now = DateTime.now();

      _tasks = _onlyOverdue
          ? result.where((task) => task.isOverdue(now)).toList()
          : result;

      _summary = TaskSummary.fromTasks(result, now);

      _state = _tasks.isEmpty ? ViewState.empty : ViewState.success;
    } catch (e) {
      _errorMessage = 'Gagal memuat tugas: $e';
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
    await loadTasks();
  }

  Future<void> setOverdueOnly(bool value) async {
    _onlyOverdue = value;
    await loadTasks();
  }

  Future<void> setSearchQuery(String value) async {
    _searchQuery = value;
    await loadTasks();
  }

  Future<void> resetFilters() async {
    _selectedCourseId = null;
    _selectedStatus = null;
    _searchQuery = '';
    _onlyOverdue = false;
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
    try {
      final updatedTask = task.copyWith(
        status: task.status == TaskStatus.done
            ? TaskStatus.todo
            : TaskStatus.done,
      );

      await _repository.update(updatedTask);
      await loadTasks();
      return null;
    } catch (e) {
      return 'Gagal mengubah status tugas: $e';
    }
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