import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/task.dart';
import '../../../data/repository/task_repository.dart';

final repoProvider = Provider((ref) => TaskRepository());

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  return TaskNotifier(ref);
});

class TaskNotifier extends StateNotifier<List<Task>> {
  final Ref ref;

  TaskNotifier(this.ref) : super([]) {
    loadTasks();
  }

  void loadTasks() {
    state = ref.read(repoProvider).getTasks();
  }

  Future<void> addTask(Task task) async {
    await Future.delayed(const Duration(seconds: 2));

    await ref.read(repoProvider).addTask(task);
    loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await ref.read(repoProvider).deleteTask(id);
    loadTasks();
  }
}
