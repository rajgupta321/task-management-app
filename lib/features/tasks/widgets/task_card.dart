import 'package:flutter/material.dart';

import '../../../data/models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final bool isBlocked;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.isBlocked,
    required this.onDelete,
  });

  Color getColor() {
    switch (task.status) {
      case "todo":
        return Colors.grey;
      case "inProgress":
        return Colors.blue;
      case "done":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isBlocked ? 0.4 : 1,
      child: Card(
        margin: const EdgeInsets.all(10),
        child: ListTile(
          title: Text(task.title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(task.description),
              Text("Due: ${task.dueDate.toLocal()}"),
            ],
          ),
          leading: CircleAvatar(backgroundColor: getColor()),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
