import 'package:flutter/material.dart';

import '../models/task.dart';

/// StatelessWidget: Tile untuk setiap task item (dipisah agar memenuhi kriteria StatelessWidget)
class TaskListTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const TaskListTile({Key? key, required this.task, required this.onTap, this.onLongPress}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textStyle = task.completed
        ? TextStyle(decoration: TextDecoration.lineThrough, color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6))
        : null;

    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(12),
      color: Theme.of(context).cardColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(width: 1.2, color: Theme.of(context).colorScheme.primary),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Icon(task.completed ? Icons.check : Icons.circle_outlined, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: Theme.of(context).textTheme.titleMedium?.merge(textStyle)),
                    const SizedBox(height: 4),
                    Text(task.description, style: Theme.of(context).textTheme.bodySmall?.merge(textStyle), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // small chevron
              Icon(Icons.chevron_right, color: Theme.of(context).iconTheme.color),
            ],
          ),
        ),
      ),
    );
  }
}