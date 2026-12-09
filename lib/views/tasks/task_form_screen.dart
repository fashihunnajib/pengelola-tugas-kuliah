import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/task_viewmodel.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, this.existing});

  final TaskItem? existing;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;

  int? _selectedCourseId;
  late DateTime _selectedDeadline;
  late TaskStatus _selectedStatus;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final task = widget.existing;

    _titleCtrl = TextEditingController(text: task?.title ?? '');
    _descriptionCtrl = TextEditingController(
      text: task?.description ?? '',
    );

    _selectedCourseId = task?.courseId;
    _selectedDeadline = task?.deadline ??
        DateTime.now().add(const Duration(days: 1));
    _selectedStatus = task?.status ?? TaskStatus.todo;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CourseViewModel>().loadCourses();
      }
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted || date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline),
    );

    if (!mounted || time == null) return;

    setState(() {
      _selectedDeadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih mata kuliah terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final task = TaskItem(
      id: widget.existing?.id,
      courseId: _selectedCourseId!,
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      deadline: _selectedDeadline,
      status: _selectedStatus,
    );

    final error = await context.read<TaskViewModel>().saveTask(task);

    if (!mounted) return;

    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    
    await context.read<CourseViewModel>().loadCourses();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existing == null
              ? 'Tugas berhasil ditambahkan.'
              : 'Tugas berhasil diperbarui.',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final courseViewModel = context.watch<CourseViewModel>();
    final courses = courseViewModel.courses;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Tugas' : 'Tambah Tugas'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<int>(
              initialValue: courses.any(
                (course) => course.id == _selectedCourseId,
              )
                  ? _selectedCourseId
                  : null,
              decoration: const InputDecoration(
                labelText: 'Mata Kuliah *',
                border: OutlineInputBorder(),
              ),
              items: courses.map((Course course) {
                return DropdownMenuItem<int>(
                  value: course.id,
                  child: Text('${course.code} - ${course.name}'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedCourseId = value);
              },
              validator: (value) =>
                  value == null ? 'Pilih mata kuliah.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Tugas *',
                hintText: 'Contoh: Membuat aplikasi Flutter',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Judul tugas wajib diisi.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                hintText: 'Tambahkan keterangan tugas (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tenggat Tugas *'),
              subtitle: Text(
                '${_selectedDeadline.day.toString().padLeft(2, '0')}/'
                '${_selectedDeadline.month.toString().padLeft(2, '0')}/'
                '${_selectedDeadline.year} '
                '${_selectedDeadline.hour.toString().padLeft(2, '0')}:'
                '${_selectedDeadline.minute.toString().padLeft(2, '0')}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: _selectDeadline,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TaskStatus>(
              initialValue: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status Tugas',
                border: OutlineInputBorder(),
              ),
              items: TaskStatus.values.map((status) {
                return DropdownMenuItem<TaskStatus>(
                  value: status,
                  child: Text(status.label),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStatus = value);
                }
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(
                _saving ? 'Menyimpan...' : 'Simpan',
              ),
            ),
          ],
        ),
      ),
    );
  }
}