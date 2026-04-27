import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskListItem extends StatelessWidget {
  final TaskModel task;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: CheckboxListTile(
        value: task.isDone,
        onChanged: onToggle,
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone ? Colors.grey : Colors.black87,
            fontWeight: task.isDone ? FontWeight.normal : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          task.isDone ? 'Đã hoàn thành ✓' : 'Chưa hoàn thành',
          style: TextStyle(
            color: task.isDone ? Colors.green : Colors.orange,
            fontSize: 12,
          ),
        ),
        secondary: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onDelete,
        ),
        activeColor: Colors.orange,
        checkColor: Colors.white,
      ),
    );
  }
}