import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/core/widgets/state_views.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/task_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/views/tasks/task_form_screen.dart';
import 'package:pengelola_tugas_kuliah/views/tasks/widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TaskViewModel>().loadTasks();
      context.read<CourseViewModel>().loadCourses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm(BuildContext context, [TaskItem? task]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(existing: task),
      ),
    );

    if (!context.mounted) return;
    await context.read<TaskViewModel>().loadTasks();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TaskItem task,
  ) async {
    final ok = await showConfirmDeleteDialog(
      context,
      title: 'Hapus Tugas?',
      content: 'Yakin ingin menghapus "${task.title}"?',
    );

    if (!ok || !context.mounted) return;

    final error = await context.read<TaskViewModel>().deleteTask(task.id!);
    if (!context.mounted) return;

    if (error == null) {
      await context.read<CourseViewModel>().loadCourses();
      if (!context.mounted) return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ?? 'Tugas "${task.title}" berhasil dihapus.',
        ),
      ),
    );
  }

  Future<void> _resetFilters(TaskViewModel vm) async {
    _searchController.clear();
    await vm.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TaskViewModel>();
    final courseVm = context.watch<CourseViewModel>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari judul atau mata kuliah...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: vm.setSearchQuery,
            ),
          ),
          _buildCourseFilter(vm, courseVm.courses),
          _buildStatusFilters(vm),
          Expanded(
            child: _buildBody(context, vm),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }

  Widget _buildCourseFilter(
    TaskViewModel vm,
    List<Course> courses,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: DropdownButtonFormField<int?>(
        key: ValueKey(vm.selectedCourseId),
        initialValue: courses.any((c) => c.id == vm.selectedCourseId)
            ? vm.selectedCourseId
            : null,
        decoration: const InputDecoration(
          labelText: 'Filter Mata Kuliah',
          border: OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          const DropdownMenuItem<int?>(
            value: null,
            child: Text('Semua Mata Kuliah'),
          ),
          ...courses.map((course) {
            return DropdownMenuItem<int?>(
              value: course.id,
              child: Text('${course.code} - ${course.name}'),
            );
          }),
        ],
        onChanged: vm.setCourseFilter,
      ),
    );
  }

  Widget _buildStatusFilters(TaskViewModel vm) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Status',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Semua'),
                selected: vm.selectedStatus == null && !vm.onlyOverdue,
                onSelected: (_) => vm.setStatusFilter(null),
              ),
              ...TaskStatus.values.map((status) {
                return ChoiceChip(
                  label: Text(status.label),
                  selected: vm.selectedStatus == status,
                  onSelected: (_) => vm.setStatusFilter(status),
                );
              }),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('Tugas Terlambat'),
                selected: vm.onlyOverdue,
                avatar: const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                ),
                onSelected: vm.setOverdueOnly,
              ),
              ActionChip(
                label: const Text('Reset Filter'),
                avatar: const Icon(Icons.refresh, size: 18),
                onPressed: () => _resetFilters(vm),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskViewModel vm) {
    switch (vm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const LoadingView(message: 'Memuat tugas...');
      case ViewState.error:
        return ErrorView(
          message: vm.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: vm.loadTasks,
        );
      case ViewState.empty:
        return const EmptyView(
          icon: Icons.assignment_outlined,
          title: 'Tugas tidak ditemukan',
          subtitle: 'Tambahkan tugas atau ubah filter pencarian.',
        );
      case ViewState.success:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: vm.tasks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final task = vm.tasks[index];

            return TaskCard(
              task: task,
              onToggleDone: () async {
                final error = await vm.toggleDone(task);

                if (!context.mounted || error == null) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
              },
              onEdit: () => _openForm(context, task),
              onDelete: () => _confirmDelete(context, task),
            );
          },
        );
    }
  }
}