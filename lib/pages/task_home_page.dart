import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../widgets/task_form.dart';
import '../widgets/task_list.dart';
import '../utils/task_storage.dart';
import '../models/task_model.dart';

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final _searchController = TextEditingController();
  final String bossEmail = 'msrahman@shakti.org.bd';
  final String ccEmail = 'mzrahman@shakti.org.bd';

  List<Task> _taskList = [];
  List<Task> _filteredTaskList = [];
  final Map<int, bool> _selectedTasks = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _searchController.addListener(_filterTasks);
  }

  Future<void> _loadTasks() async {
    final loaded = await TaskStorage.loadTasks();
    setState(() {
      _taskList = loaded;
      _filteredTaskList = List.from(_taskList);
      _selectedTasks.clear();
      for (int i = 0; i < _taskList.length; i++) {
        _selectedTasks[i] = false;
      }
    });
  }

  Future<void> _saveTasks() async {
    await TaskStorage.saveTasks(_taskList);
    _filterTasks();
  }

  void _filterTasks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredTaskList = List.from(_taskList);
      } else {
        _filteredTaskList = _taskList.where((t) {
          return t.task.toLowerCase().contains(query) ||
              t.teamMember.toLowerCase().contains(query) ||
              t.remarks.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _deleteTask(int index) {
    if (index < 0 || index >= _taskList.length) return;
    setState(() {
      _taskList.removeAt(index);
      _selectedTasks.remove(index);
    });
    _saveTasks();
  }

  void _deleteSelectedTasks() {
    final indices = _selectedTasks.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    if (indices.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No tasks selected.')));
      return;
    }

    setState(() {
      indices.sort((a, b) => b.compareTo(a));
      for (final i in indices) {
        if (i >= 0 && i < _taskList.length) {
          _taskList.removeAt(i);
          _selectedTasks.remove(i);
        }
      }
    });
    _saveTasks();
  }

  void _sortTasks(String by) {
    setState(() {
      switch (by) {
        case 'Progress':
          _taskList.sort((a, b) => a.progress.compareTo(b.progress));
          break;
        case 'Status':
          _taskList.sort((a, b) =>
              (double.tryParse(a.status) ?? 0)
                  .compareTo(double.tryParse(b.status) ?? 0));
          break;
        case 'Days':
          _taskList.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          break;
      }
    });
    _saveTasks();
  }

  Future<void> _sendMail() async {
    final selectedIndices = _selectedTasks.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    if (selectedIndices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one task!')),
      );
      return;
    }

    final buffer = StringBuffer();
    // Write greeting and intro only once
    buffer.writeln('Respected Vaia,');
    buffer.writeln("I hope you're doing well. Below is a summary of my daily tasks:");
    buffer.writeln(); // blank line
    for (final i in selectedIndices) {
      if (i < 0 || i >= _taskList.length) continue;
      final t = _taskList[i];
      final days = DateTime.now().difference(t.timestamp).inDays;

      buffer.writeln('🕒 Date: ${t.timestamp.toLocal()}');
      buffer.writeln('📋 Task: ${t.task}');
      buffer.writeln('👥 Team Member: ${t.teamMember}');
      buffer.writeln('📈 Work Status: ${t.status}');
      buffer.writeln('✅ Progress: ${t.progress}');
      buffer.writeln('🗓 Days: $days');
      buffer.writeln('🗒 Remarks: ${t.remarks}');
      buffer.writeln('\n---------------------------------------\n');
    }

    final subject = Uri.encodeComponent(
     // 'Daily Task Report - ${DateTime.now().toLocal()}',
      'Daily Task Report',
    );
    final body = Uri.encodeComponent(buffer.toString());
    final mailtoLink =
        'mailto:$bossEmail?cc=$ccEmail&subject=$subject&body=$body';

    try {
      final launched = await launchUrlString(
        mailtoLink,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw 'No email app found';
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open email client: $e')),
      );
    }
  }

  Future<void> _clearAllTasks() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Tasks'),
        content: const Text('Are you sure you want to delete all tasks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Clear All'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await TaskStorage.clearTasks();
    setState(() {
      _taskList.clear();
      _filteredTaskList.clear();
      _selectedTasks.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Task Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.email_outlined),
            tooltip: 'Send Selected Tasks',
            onPressed: _sendMail,
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Clear All Tasks',
            onPressed: _clearAllTasks,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TaskForm(
              addTaskCallback: (task) {
                setState(() {
                  _taskList.add(task);
                  _selectedTasks[_taskList.length - 1] = false;
                });
                _saveTasks();
              },
              sortTaskCallback: _sortTasks,
              deleteSelectedCallback: _deleteSelectedTasks,
              searchController: _searchController,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TaskList(
                taskList: _filteredTaskList,
                selectedTasks: _selectedTasks,
                deleteTask: _deleteTask,
                updateTask: (index, updatedTask) {
                  if (index < 0 || index >= _taskList.length) return;
                  setState(() {
                    _taskList[index] = updatedTask;
                  });
                  _saveTasks();
                },
                onSelect: (index, value) {
                  setState(() {
                    _selectedTasks[index] = value;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
