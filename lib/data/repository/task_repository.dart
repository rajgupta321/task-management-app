import 'package:hive/hive.dart';

import '../models/task.dart';

class TaskRepository {
  final box = Hive.box('tasks');

  List<Task> getTasks() {
    return box.values
        .map((e) => Task.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> addTask(Task task) async {
    await box.put(task.id, task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await box.delete(id);
  }
}
