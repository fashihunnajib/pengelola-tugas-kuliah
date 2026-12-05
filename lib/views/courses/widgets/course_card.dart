import 'package:flutter/material.dart';
import 'package:pengelola_tugas_kuliah/data/models/course.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final badgeColor = Color(course.colorValue);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: badgeColor.withValues(alpha: 0.16),
          foregroundColor: badgeColor,
          child: Text(
            course.code.length >= 2
                ? course.code.substring(0, 2).toUpperCase()
                : course.code.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        title: Text(course.name),
        subtitle: Text(
          [
            course.code,
            if (course.lecturer.isNotEmpty) course.lecturer,
            '${course.taskCount} tugas',
          ].join(' â€¢ '),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
