import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskList extends StatelessWidget {
  final List<Task> taskList;
  final Map<int, bool> selectedTasks;
  final Function(int) deleteTask;
  final Function(int, Task) updateTask;
  final Function(int, bool) onSelect;

  const TaskList({
    super.key,
    required this.taskList,
    required this.selectedTasks,
    required this.deleteTask,
    required this.updateTask,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (taskList.isEmpty) {
      return const Center(
        child: Text(
          'No tasks found.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: taskList.length,
      itemBuilder: (context, index) {
        final t = taskList[index];
        final days = DateTime.now().difference(t.timestamp).inDays;

        // Determine color and progress percentage
        Color progressColor;
        double progressPercent;
        switch (t.progress) {
          case 'Completed':
            progressColor = Colors.green;
            progressPercent = 1.0;
            break;
          case 'In Progress':
            progressColor = Colors.orange;
            progressPercent = (double.tryParse(t.status) ?? 0) / 100.0;
            break;
          default:
            progressColor = Colors.grey;
            progressPercent = 0.0;
        }

        // Generate initials from team member name
        final initials = t.teamMember
            .split(' ')
            .where((e) => e.isNotEmpty)
            .map((e) => e[0])
            .take(2)
            .join()
            .toUpperCase();

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              // Task update dialog
              final updatedTask = await showDialog<Task>(
                context: context,
                builder: (ctx) {
                  final taskController = TextEditingController(text: t.task);
                  final teamController = TextEditingController(text: t.teamMember);
                  final statusController = TextEditingController(text: t.status);
                  final remarksController = TextEditingController(text: t.remarks);
                  String progress = t.progress;

                  return AlertDialog(
                    title: const Text('Update Task'),
                    content: SingleChildScrollView(
                      child: Column(
                        children: [
                          TextFormField(
                            controller: taskController,
                            decoration: const InputDecoration(
                              labelText: 'Task Name',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: teamController,
                            decoration: const InputDecoration(
                              labelText: 'Team Member',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: statusController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Work Status (%)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonFormField<String>(
                            value: progress,
                            items: const [
                              DropdownMenuItem(
                                value: 'Not Started',
                                child: Text('Not Started'),
                              ),
                              DropdownMenuItem(
                                value: 'In Progress',
                                child: Text('In Progress'),
                              ),
                              DropdownMenuItem(
                                value: 'Completed',
                                child: Text('Completed'),
                              ),
                            ],
                            onChanged: (val) => progress = val!,
                            decoration: const InputDecoration(
                              labelText: 'Progress',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: remarksController,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Remarks',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(ctx).pop(
                            Task(
                              task: taskController.text,
                              teamMember: teamController.text,
                              status: statusController.text,
                              progress: progress,
                              remarks: remarksController.text,
                              timestamp: t.timestamp,
                            ),
                          );
                        },
                        child: const Text('Update'),
                      ),
                    ],
                  );
                },
              );

              if (updatedTask != null) {
                updateTask(index, updatedTask);
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Checkbox(
                    value: selectedTasks[index] ?? false,
                    onChanged: (val) => onSelect(index, val ?? false),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.blue.shade400,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.task,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: progressPercent,
                                color: progressColor,
                                backgroundColor: Colors.grey.shade300,
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${t.status}%'),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Team: ${t.teamMember} • Days: $days',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        if (t.remarks.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Remarks: ${t.remarks}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => deleteTask(index),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
