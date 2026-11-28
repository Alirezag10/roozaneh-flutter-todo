import 'package:material_ui/material_ui.dart';

import '../models/task.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onChanged,
    required this.onEdit,
  });

  final Task task;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedColor = theme.colorScheme.onSurfaceVariant;
    final decoration = task.isCompleted ? TextDecoration.lineThrough : null;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: onChanged,
          semanticLabel: 'انجام ${task.title}',
        ),
        title: Text(
          task.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: task.isCompleted ? completedColor : null,
            decoration: decoration,
          ),
        ),
        subtitle: task.description.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: completedColor,
                    decoration: decoration,
                  ),
                ),
              ),
        trailing: IconButton(
          tooltip: 'ویرایش ${task.title}',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
      ),
    );
  }
}
