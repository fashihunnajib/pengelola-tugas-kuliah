import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pengelola_tugas_kuliah/core/theme/app_theme.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';
import 'package:pengelola_tugas_kuliah/viewmodels/course_viewmodel.dart';

class CourseFormScreen extends StatefulWidget {
  const CourseFormScreen({super.key, this.existing});

  final Course? existing;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _lecturerCtrl;
  late int _selectedColor;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _codeCtrl = TextEditingController(text: c?.code ?? '');
    _nameCtrl = TextEditingController(text: c?.name ?? '');
    _lecturerCtrl = TextEditingController(text: c?.lecturer ?? '');
    _selectedColor = c?.colorValue ?? AppTheme.courseColors.first;
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _lecturerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final course = Course(
      id: widget.existing?.id,
      code: _codeCtrl.text.trim().toUpperCase(),
      name: _nameCtrl.text.trim(),
      lecturer: _lecturerCtrl.text.trim(),
      colorValue: _selectedColor,
    );

    final error = await context.read<CourseViewModel>().saveCourse(course);
    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existing == null
              ? 'Mata kuliah berhasil ditambahkan.'
              : 'Mata kuliah berhasil diperbarui.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Mata Kuliah' : 'Tambah Mata Kuliah'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Kode Mata Kuliah *',
                hintText: 'Contoh: TRPL301',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Kode wajib diisi.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Kuliah *',
                hintText: 'Contoh: Pemrograman Perangkat Bergerak',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi.' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lecturerCtrl,
              decoration: const InputDecoration(
                labelText: 'Dosen Pengampu (Opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Warna Penanda'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: AppTheme.courseColors.map((hex) {
                final selected = hex == _selectedColor;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(hex),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
