import 'package:flutter/material.dart';
import 'package:pengelola_tugas_kuliah/core/utils/date_formatter.dart';
import 'package:pengelola_tugas_kuliah/data/models/task_item.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggleDone,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskItem task;
  final VoidCallback onToggleDone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isOverdue = task.isOverdue();
    final isDone = task.status == TaskStatus.done;

    final statusColor = switch (task.status) {
      TaskStatus.todo => Colors.orange,
      TaskStatus.inProgress => Colors.blue,
      TaskStatus.done => Colors.green,
    };

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isOverdue
            ? BorderSide(
                color: Theme.of(context).colorScheme.error,
                width: 1.5,
              )
            : BorderSide.none,
      ),
      child: ListTile(
        leading: Checkbox(
          value: isDone,
          onChanged: (_) => onToggleDone(),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.courseName != null)
                Text(task.courseName!),
              const SizedBox(height: 4),
              Text(
                DateFormatter.formatDateTime(task.deadline),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _buildBadge(
                    task.status.label,
                    statusColor,
                  ),
                  if (isOverdue)
                    _buildBadge(
                      'Terlambat',
                      Colors.red,
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                DateFormatter.relativeDeadline(task.deadline),
                style: TextStyle(
                  color: isOverdue ? Colors.red : null,
                  fontWeight:
                      isOverdue ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit_outlined),
                title: Text('Ubah'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete_outline),
                title: Text('Hapus'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}