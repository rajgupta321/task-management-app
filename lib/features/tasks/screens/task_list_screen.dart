import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  String searchQuery = '';
  String? selectedStatus;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);

    return Scaffold(
      appBar: AppBar(title: const Text("Tasks"), centerTitle: true),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),

      body: Column(
        children: [
          /// 🔍 SEARCH + FILTER
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Search tasks...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) {
                    setState(() => searchQuery = val.toLowerCase());
                  },
                ),

                const SizedBox(height: 10),

                DropdownButtonFormField<String?>(
                  value: selectedStatus,
                  hint: const Text("Filter by Status"),
                  onChanged: (val) {
                    setState(() => selectedStatus = val);
                  },
                  items: const [
                    DropdownMenuItem(value: null, child: Text("All")),
                    DropdownMenuItem(value: "todo", child: Text("To-Do")),
                    DropdownMenuItem(
                      value: "inProgress",
                      child: Text("In Progress"),
                    ),
                    DropdownMenuItem(value: "done", child: Text("Done")),
                  ],
                ),
              ],
            ),
          ),

          /// 📋 TASK LIST
          Expanded(
            child: Builder(
              builder: (_) {
                final filtered = tasks.where((t) {
                  final matchSearch = t.title.toLowerCase().contains(
                    searchQuery,
                  );

                  final matchStatus =
                      selectedStatus == null || t.status == selectedStatus;

                  return matchSearch && matchStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text("No Tasks Found"));
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final task = filtered[i];

                    bool isBlocked = false;

                    if (task.blockedBy != null) {
                      final blocker = tasks.firstWhere(
                        (t) => t.id == task.blockedBy,
                        orElse: () => task,
                      );

                      isBlocked = blocker.status != "done";
                    }

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddTaskScreen(existingTask: task),
                          ),
                        );
                      },
                      child: TaskCard(
                        task: task,
                        isBlocked: isBlocked,
                        onDelete: () =>
                            ref.read(taskProvider.notifier).deleteTask(task.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
