import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/task.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  final Task? existingTask;

  const AddTaskScreen({super.key, this.existingTask});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  DateTime? selectedDate;
  String status = "todo";
  String? blockedId;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadDraft();

    /// 🔥 EDIT MODE
    if (widget.existingTask != null) {
      final t = widget.existingTask!;
      titleCtrl.text = t.title;
      descCtrl.text = t.description;
      selectedDate = t.dueDate;
      status = t.status;
      blockedId = t.blockedBy;
    }
  }

  void loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    titleCtrl.text = prefs.getString("draft_title") ?? '';
    descCtrl.text = prefs.getString("draft_desc") ?? '';
  }

  Future<void> saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("draft_title", titleCtrl.text);
    prefs.setString("draft_desc", descCtrl.text);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTask != null ? "Edit Task" : "Add Task"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: "Description"),
              ),

              const SizedBox(height: 10),

              /// DATE
              ElevatedButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                    initialDate: selectedDate ?? DateTime.now(),
                  );
                  if (d != null) setState(() => selectedDate = d);
                },
                child: Text(
                  selectedDate == null
                      ? "Pick Date"
                      : selectedDate.toString().split(' ')[0],
                ),
              ),

              /// STATUS
              DropdownButton<String>(
                value: status,
                isExpanded: true,
                onChanged: (v) => setState(() => status = v!),
                items: const [
                  DropdownMenuItem(value: "todo", child: Text("To-Do")),
                  DropdownMenuItem(
                    value: "inProgress",
                    child: Text("In Progress"),
                  ),
                  DropdownMenuItem(value: "done", child: Text("Done")),
                ],
              ),

              /// BLOCKED
              DropdownButton<String?>(
                hint: const Text("Blocked By"),
                value: blockedId,
                isExpanded: true,
                onChanged: (v) => setState(() => blockedId = v),
                items: [
                  const DropdownMenuItem(value: null, child: Text("None")),
                  ...tasks.map(
                    (t) => DropdownMenuItem(value: t.id, child: Text(t.title)),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// SAVE
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        setState(() => isLoading = true);

                        await saveDraft();

                        final task = Task(
                          id:
                              widget.existingTask?.id ??
                              DateTime.now().millisecondsSinceEpoch.toString(),
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          dueDate: selectedDate ?? DateTime.now(),
                          status: status,
                          blockedBy: blockedId,
                        );

                        await ref.read(taskProvider.notifier).addTask(task);

                        setState(() => isLoading = false);
                        Navigator.pop(context);
                      },
                child: isLoading
                    ? const CircularProgressIndicator()
                    : const Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
