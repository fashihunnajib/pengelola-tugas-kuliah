import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/core/state/view_state.dart';
import 'package:pengelola_tugas_kuliah/core/widgets/state_views.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/views/courses/course_form_screen.dart';
import 'package:pengelola_tugas_kuliah/views/courses/widgets/course_card.dart';

class CourseListScreen extends StatelessWidget {
  const CourseListScreen({super.key});

  Future<void> _openForm(BuildContext context, [Course? course]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseFormScreen(existing: course)),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Course course) async {
    final ok = await showConfirmDeleteDialog(
      context,
      title: 'Hapus Mata Kuliah?',
      content: 'Yakin ingin menghapus "${course.name}"?',
    );
    if (!ok || !context.mounted) return;

    final error = await context.read<CourseViewModel>().deleteCourse(course.id!);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Mata kuliah "${course.name}" berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CourseViewModel>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari kode atau nama mata kuliah...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: vm.setSearchQuery,
            ),
          ),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Mata Kuliah'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, CourseViewModel vm) {
    switch (vm.state) {
      case ViewState.initial:
      case ViewState.loading:
        return const LoadingView(message: 'Memuat mata kuliah...');
      case ViewState.error:
        return ErrorView(
          message: vm.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: vm.loadCourses,
        );
      case ViewState.empty:
        // Bedakan "belum ada data" dengan "pencarian tidak ditemukan".
        if (vm.isSearching) {
          return const EmptyView(
            icon: Icons.search_off,
            title: 'Mata kuliah tidak ditemukan',
            subtitle: 'Coba kata kunci lain.',
          );
        }
        return EmptyView(
          icon: Icons.menu_book_outlined,
          title: 'Belum ada mata kuliah',
          subtitle: 'Tambahkan mata kuliah terlebih dahulu sebelum membuat tugas.',
          actionLabel: 'Tambah Mata Kuliah',
          onAction: () => _openForm(context),
        );
      case ViewState.success:
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: vm.courses.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final course = vm.courses[index];
            return CourseCard(
              course: course,
              onEdit: () => _openForm(context, course),
              onDelete: () => _confirmDelete(context, course),
            );
          },
        );
    }
  }
}
