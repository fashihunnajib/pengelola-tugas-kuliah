import 'package:flutter_test/flutter_test.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/data/repositories/task_repository.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/task_viewmodel.dart';

class FakeTaskRepository implements TaskRepository {
  final List<TaskItem> _items = [];
  int _nextId = 1;
  bool shouldFail = false;

  @override
  Future<List<TaskItem>> getAll({
    int? courseId,
    TaskStatus? status,
    String query = '',
  }) async {
    if (shouldFail) throw Exception('Simulasi error penyimpanan');
    return _items.where((t) {
      if (courseId != null && t.courseId != courseId) return false;
      if (status != null && t.status != status) return false;
      if (query.isNotEmpty &&
          !t.title.toLowerCase().contains(query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<int> insert(TaskItem task) async {
    final id = _nextId++;
    _items.add(task.copyWith(id: id, courseName: 'Pemrograman Bergerak'));
    return id;
  }

  @override
  Future<int> update(TaskItem task) async {
    final idx = _items.indexWhere((t) => t.id == task.id);
    if (idx != -1) _items[idx] = task;
    return 1;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((t) => t.id == id);
  }
}

void main() {
  test('TaskViewModel mengelola state empty -> success & update ringkasan',
          () async {
        final repo = FakeTaskRepository();
        final vm = TaskViewModel(repo);

        await vm.loadTasks();
        expect(vm.state, ViewState.empty);
        expect(vm.summary.total, 0);

        // Tambah tugas yang sudah melewati tenggat
        await vm.saveTask(
          TaskItem(
            courseId: 1,
            title: 'Tugas SQLite',
            deadline: DateTime.now().subtract(const Duration(days: 1)),
          ),
        );

        expect(vm.state, ViewState.success);
        expect(vm.summary.total, 1);
        expect(vm.summary.overdue, 1);

        // Tandai selesai -> overdue harus berkurang jadi 0
        await vm.toggleDone(vm.tasks.first);
        expect(vm.summary.completed, 1);
        expect(vm.summary.overdue, 0);
      });

  test('TaskViewModel masuk state error ketika repository gagal', () async {
    final repo = FakeTaskRepository()..shouldFail = true;
    final vm = TaskViewModel(repo);

    await vm.loadTasks();
    expect(vm.state, ViewState.error);
    expect(vm.errorMessage, isNotNull);
  });
}
