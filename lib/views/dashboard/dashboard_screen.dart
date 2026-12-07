import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/core/utils/date_formatter.dart';
import 'package:pengelola_tugas_kuliah/core/widgets/state_views.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/task_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTasksTab});
  final VoidCallback onOpenTasksTab;

  @override
  Widget build(BuildContext context) {
    final taskVm = context.watch<TaskViewModel>();
    final courseVm = context.watch<CourseViewModel>();

    if (taskVm.state == ViewState.loading && taskVm.allTasks.isEmpty) {
      return const LoadingView(message: 'Memuat ringkasan...');
    }
    if (taskVm.state == ViewState.error) {
      return ErrorView(
        message: taskVm.errorMessage ?? 'Gagal memuat ringkasan.',
        onRetry: taskVm.loadTasks,
      );
    }

    final summary = taskVm.summary;
    final colors = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: () async {
        await courseVm.loadCourses();
        await taskVm.loadTasks();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              _StatCard('Total Tugas', summary.total, colors.primary),
              _StatCard('Belum Selesai', summary.pending, Colors.orange.shade700),
              _StatCard('Selesai', summary.completed, Colors.green.shade700),
              _StatCard('Terlambat', summary.overdue, colors.error),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Tenggat Terdekat & Terlambat',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (taskVm.priorityTasks.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Semua tugas sudah selesai atau belum ada tugas.'),
              ),
            )
          else
            ...taskVm.priorityTasks.map((task) {
              final overdue = task.isOverdue();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: Icon(
                      overdue ? Icons.warning_amber : Icons.schedule,
                      color: overdue ? colors.error : colors.primary,
                    ),
                    title: Text(task.title),
                    subtitle: Text(
                      '${task.courseName ?? '-'} • '
                          '${DateFormatter.relativeDeadline(task.deadline)}',
                    ),
                    onTap: onOpenTasksTab,
                  ),
                ),
              );
            }),
          const SizedBox(height: 16),
          Text(
            'Ringkasan per Mata Kuliah',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (courseVm.courses.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada mata kuliah terdaftar.'),
              ),
            )
          else
            ...courseVm.courses.map(
                  (course) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 8,
                      backgroundColor: Color(course.colorValue),
                    ),
                    title: Text(course.name),
                    trailing: Text('${course.taskCount} tugas'),
                    onTap: () {
                      taskVm.setCourseFilter(course.id);
                      onOpenTasksTab();
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.label, this.value, this.accent);
  final String label;
  final int value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$value',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(color: accent, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
