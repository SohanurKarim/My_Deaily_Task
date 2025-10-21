// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:my_task/pages/user_info_update.dart';
// import 'package:url_launcher/url_launcher_string.dart';
// import '../utils/user_storage.dart' show UserStorage, UserInfo;
// import '../widgets/task_form.dart';
// import '../widgets/task_list.dart' as tl;
// import '../utils/task_storage.dart';
// import '../models/task_model.dart';
//
// class TaskHomePage extends StatefulWidget {
//   final VoidCallback? toggleTheme;
//   const TaskHomePage({super.key, this.toggleTheme});
//
//   @override
//   State<TaskHomePage> createState() => _TaskHomePageState();
// }
//
// class _TaskHomePageState extends State<TaskHomePage> {
//   final _searchController = TextEditingController();
//   bool _isDarkMode = false; // Track theme mode locally
//
//   List<Task> _taskList = [];
//   List<Task> _filteredTaskList = [];
//   final Map<int, bool> _selectedTasks = {};
//
//   @override
//   void initState() {
//     super.initState();
//     _loadTasks();
//    // _isDarkMode = widget.toggleTheme != null && Theme.of(context).brightness == Brightness.dark;
//     _searchController.addListener(_filterTasks);
//   }
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Now it's safe to read inherited widgets
//     _isDarkMode = Theme.of(context).brightness == Brightness.dark;
//   }
//
//   /// 🔹 Load tasks from local storage
//   Future<void> _loadTasks() async {
//     final loaded = await TaskStorage.loadTasks();
//     setState(() {
//       _taskList = loaded;
//       _filteredTaskList = List.from(_taskList);
//       _selectedTasks
//         ..clear()
//         ..addEntries(List.generate(_taskList.length, (i) => MapEntry(i, false)));
//     });
//   }
//
//   /// 🔹 Save updated tasks
//   Future<void> _saveTasks() async {
//     await TaskStorage.saveTasks(_taskList);
//     _filterTasks();
//   }
//
//   /// 🔹 Filter tasks by search text
//   void _filterTasks() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredTaskList = query.isEmpty
//           ? List.from(_taskList)
//           : _taskList.where((t) {
//         return t.task.toLowerCase().contains(query) ||
//             t.teamMember.toLowerCase().contains(query) ||
//             t.remarks.toLowerCase().contains(query);
//       }).toList();
//     });
//   }
//
//   /// 🔹 Delete a single task
//   void _deleteTask(int index) {
//     if (index < 0 || index >= _taskList.length) return;
//     setState(() {
//       _taskList.removeAt(index);
//       _selectedTasks.remove(index);
//     });
//     _saveTasks();
//   }
//
//   /// 🔹 Delete all selected tasks
//   void _deleteSelectedTasks() {
//     final indices = _selectedTasks.entries
//         .where((e) => e.value)
//         .map((e) => e.key)
//         .toList();
//
//     if (indices.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('No tasks selected.')),
//       );
//       return;
//     }
//
//     setState(() {
//       indices.sort((a, b) => b.compareTo(a));
//       for (final i in indices) {
//         if (i >= 0 && i < _taskList.length) {
//           _taskList.removeAt(i);
//           _selectedTasks.remove(i);
//         }
//       }
//     });
//     _saveTasks();
//   }
//
//   /// 🔹 Sort tasks
//   void _sortTasks(String by) {
//     setState(() {
//       switch (by) {
//         case 'Progress':
//           _taskList.sort((a, b) => a.progress.compareTo(b.progress));
//           break;
//         case 'Status':
//           _taskList.sort((a, b) => (double.tryParse(a.status) ?? 0)
//               .compareTo(double.tryParse(b.status) ?? 0));
//           break;
//         case 'Days':
//           _taskList.sort((a, b) => a.timestamp.compareTo(b.timestamp));
//           break;
//       }
//     });
//     _saveTasks();
//   }
//
//   /// 🔹 Send selected tasks via email
//   Future<void> _sendMail() async {
//     final user = await UserStorage.getUserInfo();
//
//     final bossEmail = user?.supervisorEmail ?? 'msrahman@shakti.org.bd';
//     final ccEmail = user?.ccEmail ?? 'mzrahman@shakti.org.bd';
//     final greeting = user?.greeting ?? 'Respected Vaia,';
//
//     final selectedIndices = _selectedTasks.entries
//         .where((entry) => entry.value)
//         .map((entry) => entry.key)
//         .toList();
//
//     if (selectedIndices.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Select at least one task!')),
//       );
//       return;
//     }
//
//     final buffer = StringBuffer()
//       ..writeln(greeting)
//       ..writeln("I hope you're doing well. Below is a summary of my daily tasks:\n");
//
//     for (final i in selectedIndices) {
//       if (i < 0 || i >= _taskList.length) continue;
//       final t = _taskList[i];
//       final days = DateTime.now().difference(t.timestamp).inDays;
//
//       buffer
//         ..writeln('🕒 Date: ${t.timestamp.toLocal()}')
//         ..writeln('📋 Task: ${t.task}')
//         ..writeln('👥 Team Member: ${t.teamMember}')
//         ..writeln('📈 Work Status: ${t.status} %')
//         ..writeln('✅ Progress: ${t.progress}')
//         ..writeln('🗓 Days: $days')
//         ..writeln('🗒 Remarks: ${t.remarks}')
//         ..writeln('---------------------------------------\n');
//     }
//
//     final subject = Uri.encodeComponent('Daily Task Report');
//     final body = Uri.encodeComponent(buffer.toString());
//     final mailtoLink =
//         'mailto:$bossEmail?cc=$ccEmail&subject=$subject&body=$body';
//
//     try {
//       final launched = await launchUrlString(
//         mailtoLink,
//         mode: LaunchMode.externalApplication,
//       );
//       if (!launched) throw 'No email app found';
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Could not open email client: $e')),
//       );
//     }
//   }
//
//   /// 🔹 Clear all tasks with confirmation
//   Future<void> _clearAllTasks() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Clear All Tasks'),
//         content: const Text('Are you sure you want to delete all tasks?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Yes, Clear All'),
//           ),
//         ],
//       ),
//     );
//
//     if (confirm != true) return;
//
//     await TaskStorage.clearTasks();
//     setState(() {
//       _taskList.clear();
//       _filteredTaskList.clear();
//       _selectedTasks.clear();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Daily Task Tracker'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.email_outlined),
//             tooltip: 'Send Selected Tasks',
//             onPressed: _sendMail,
//           ),
//           IconButton(
//             icon: const Icon(Icons.delete_forever),
//             tooltip: 'Clear All Tasks',
//             onPressed: _clearAllTasks,
//           ),
//         ],
//       ),
//
//       drawer: FutureBuilder<UserInfo?>(
//         future: UserStorage.getUserInfo(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) return const SizedBox.shrink();
//           final user = snapshot.data!;
//           return Drawer(
//             child: Column(
//               children: [
//                 // Top header
//                 Container(
//                   height: 220,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: Theme.of(context).brightness == Brightness.dark
//                           ? [Colors.grey[900]!, Colors.grey[850]!]
//                           : [Colors.indigo.shade700, Colors.blueAccent.shade400],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(30),
//                       bottomRight: Radius.circular(30),
//                     ),
//                   ),
//                   child: Stack(
//                     children: [
//                       Padding(
//                         padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 40),
//                         child: Row(
//                           children: [
//                             CircleAvatar(
//                               radius: 45,
//                               backgroundColor: Theme.of(context).brightness == Brightness.dark
//                                   ? Colors.indigoAccent
//                                   : Colors.indigo.shade200,
//                               child: const Icon(
//                                 Icons.person,
//                                 size: 40,
//                                 color: Colors.white,
//                               ),
//                             ),
//                             const SizedBox(width: 16),
//                             Expanded(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     user.name,
//                                     style: const TextStyle(
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     'EIN: ${user.ein}',
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       color: Colors.white70,
//                                     ),
//                                   ),
//                                   Text(
//                                     user.workstation,
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       color: Colors.white70,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Expanded ListView for drawer items
//                 Expanded(
//                   child: ListView(
//                     padding: EdgeInsets.zero,
//                     children: [
//                       ListTile(
//                         leading: const Icon(Icons.person),
//                         title: const Text('Profile'),
//                         onTap: () {
//                           Navigator.pop(context);
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => UserInfoUpdate(onSave: () {
//                                 setState(() {});
//                               }),
//                             ),
//                           );
//                         },
//                       ),
//                       if (widget.toggleTheme != null)
//                         SwitchListTile(
//                           secondary: const Icon(Icons.brightness_6),
//                           title: Text(_isDarkMode ? 'Dark Mode' : 'Light Mode'),
//                           value: _isDarkMode,
//                           onChanged: (val) {
//                             setState(() {
//                               _isDarkMode = val;
//                             });
//                             widget.toggleTheme?.call();
//                           },
//                         ),
//                       ListTile(
//                         leading: const Icon(Icons.exit_to_app, color: Colors.red),
//                         title: const Text(
//                           'Exit App',
//                           style: TextStyle(color: Colors.red),
//                         ),
//                         onTap: () async {
//                           Navigator.pop(context);
//                           final confirm = await showDialog<bool>(
//                             context: context,
//                             builder: (ctx) => AlertDialog(
//                               title: const Text('Exit App'),
//                               content: const Text('Are you sure you want to exit the app?'),
//                               actions: [
//                                 TextButton(
//                                   onPressed: () => Navigator.pop(ctx, false),
//                                   child: const Text(
//                                     'No',
//                                     style: TextStyle(color: Colors.green),
//                                   ),
//                                 ),
//                                 ElevatedButton(
//                                   onPressed: () => Navigator.pop(ctx, true),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.redAccent,
//                                   ),
//                                   child: const Text(
//                                     'Yes',
//                                     style: TextStyle(color: Colors.white),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//
//                           if (confirm == true) {
//                             SystemNavigator.pop();
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // Footer always at bottom
//                 Container(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   width: double.infinity,
//                   color: Theme.of(context).brightness == Brightness.dark
//                       ? Colors.grey[850]
//                       : Colors.grey[200],
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: const [
//                       Text(
//                         'App Version: v0.1',
//                         style: TextStyle(fontSize: 12, color: Colors.grey),
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         '© 2025 shakti.org.bd',
//                         style: TextStyle(fontSize: 12, color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             tf.TaskForm(
//               addTaskCallback: (task) {
//                 setState(() {
//                   _taskList.add(task);
//                   _selectedTasks[_taskList.length - 1] = false;
//                 });
//                 _saveTasks();
//               },
//               sortTaskCallback: _sortTasks,
//               deleteSelectedCallback: _deleteSelectedTasks,
//               searchController: _searchController,
//             ),
//
//             // TaskForm(
//             //   addTaskCallback: (task) {
//             //     setState(() {
//             //       _taskList.add(task);
//             //       _selectedTasks[_taskList.length - 1] = false;
//             //     });
//             //     _saveTasks();
//             //   },
//             //   sortTaskCallback: _sortTasks,
//             //   deleteSelectedCallback: _deleteSelectedTasks,
//             //   searchController: _searchController,
//             // ),
//             const SizedBox(height: 10),
//             Expanded(
//               child: tl.TaskList(
//                 taskList: _filteredTaskList,
//                 selectedTasks: _selectedTasks,
//                 deleteTask: _deleteTask,
//                 updateTask: (index, updatedTask) {
//                   if (index < 0 || index >= _taskList.length) return;
//                   setState(() {
//                     _taskList[index] = updatedTask;
//                   });
//                   _saveTasks();
//                 },
//                 onSelect: (index, value) {
//                   setState(() {
//                     _selectedTasks[index] = value;
//                   });
//                 },
//               ),
//
//               // TaskList(
//               //   taskList: _filteredTaskList,
//               //   selectedTasks: _selectedTasks,
//               //   deleteTask: _deleteTask,
//               //   updateTask: (index, updatedTask) {
//               //     if (index < 0 || index >= _taskList.length) return;
//               //     setState(() {
//               //       _taskList[index] = updatedTask;
//               //     });
//               //     _saveTasks();
//               //   },
//               //   onSelect: (index, value) {
//               //     setState(() {
//               //       _selectedTasks[index] = value;
//               //     });
//               //   },
//               // ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// //*******************************
//
//
//
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_task/pages/user_info_update.dart';
import 'package:url_launcher/url_launcher_string.dart';
import '../utils/user_storage.dart' show UserStorage, UserInfo;
import '../widgets/task_form.dart';
import '../widgets/task_list.dart' as tl;
import '../utils/task_storage.dart';
import '../models/task_model.dart';

class TaskHomePage extends StatefulWidget {
  final VoidCallback? toggleTheme;
  const TaskHomePage({super.key, this.toggleTheme});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final _searchController = TextEditingController();
  bool _isDarkMode = false;

  List<Task> _taskList = [];
  List<Task> _filteredTaskList = [];
  final Map<int, bool> _selectedTasks = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _searchController.addListener(_filterTasks);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isDarkMode = Theme.of(context).brightness == Brightness.dark;
  }

  Future<void> _loadTasks() async {
    final loaded = await TaskStorage.loadTasks();
    setState(() {
      _taskList = loaded;
      _filteredTaskList = List.from(_taskList);
      _selectedTasks
        ..clear()
        ..addEntries(List.generate(_taskList.length, (i) => MapEntry(i, false)));
    });
  }

  Future<void> _saveTasks() async {
    await TaskStorage.saveTasks(_taskList);
    _filterTasks();
  }

  void _filterTasks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredTaskList = query.isEmpty
          ? List.from(_taskList)
          : _taskList.where((t) {
        return t.task.toLowerCase().contains(query) ||
            t.teamMember.toLowerCase().contains(query) ||
            t.remarks.toLowerCase().contains(query);
      }).toList();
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
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    if (indices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No tasks selected.')),
      );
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
              (double.tryParse(a.status) ?? 0).compareTo(double.tryParse(b.status) ?? 0));
          break;
        case 'Days':
          _taskList.sort((a, b) => a.timestamp.compareTo(b.timestamp));
          break;
      }
    });
    _saveTasks();
  }
  Future<void> _sendMail() async {
    final user = await UserStorage.getUserInfo();
    final bossEmail = user?.supervisorEmail ?? 'msrahman@shakti.org.bd';
    final ccEmail = user?.ccEmail ?? 'mzrahman@shakti.org.bd';
    final greeting = user?.greeting ?? 'Respected Vaia,';
    final userName = user?.name ?? 'User'; // Get user name for subject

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

    final buffer = StringBuffer()
      ..writeln(greeting);

    for (final i in selectedIndices) {
      if (i < 0 || i >= _taskList.length) continue;
      final t = _taskList[i];
      final days = DateTime.now().difference(t.timestamp).inDays;

      buffer
        ..writeln('🕒 Date: ${t.timestamp.toLocal()}')
        ..writeln('📋 Task: ${t.task}')
        ..writeln('👥 Team Member: ${t.teamMember}')
        ..writeln('📈 Work Status: ${t.status}%')
        ..writeln('✅ Progress: ${t.progress}')
        ..writeln('🗓 Deadline: ${t.deadline != null ? "${t.deadline!.day}/${t.deadline!.month}/${t.deadline!.year}" : "N/A"}')
        ..writeln('🗒 Remarks: ${t.remarks}')
        ..writeln('---------------------------------------\n');
    }

    final subject = Uri.encodeComponent('Daily Task Report of ($userName)');
    final body = Uri.encodeComponent(buffer.toString());
    final mailtoLink = 'mailto:$bossEmail?cc=$ccEmail&subject=$subject&body=$body';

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

  // Future<void> _sendMail() async {
  //   final user = await UserStorage.getUserInfo();
  //   final bossEmail = user?.supervisorEmail ?? 'msrahman@shakti.org.bd';
  //   final ccEmail = user?.ccEmail ?? 'mzrahman@shakti.org.bd';
  //   final greeting = user?.greeting ?? 'Respected Vaia,';
  //
  //   final selectedIndices = _selectedTasks.entries
  //       .where((entry) => entry.value)
  //       .map((entry) => entry.key)
  //       .toList();
  //
  //   if (selectedIndices.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Select at least one task!')),
  //     );
  //     return;
  //   }
  //
  //   final buffer = StringBuffer()
  //     ..writeln(greeting);
  //    // ..writeln("I hope you're doing well. Below is a summary of my daily tasks:\n");
  //
  //   for (final i in selectedIndices) {
  //     if (i < 0 || i >= _taskList.length) continue;
  //     final t = _taskList[i];
  //     final days = DateTime.now().difference(t.timestamp).inDays;
  //
  //     buffer
  //       ..writeln('🕒 Date: ${t.timestamp.toLocal()}')
  //       ..writeln('📋 Task: ${t.task}')
  //       ..writeln('👥 Team Member: ${t.teamMember}')
  //       ..writeln('📈 Work Status: ${t.status}%')
  //       ..writeln('✅ Progress: ${t.progress}')
  //       ..writeln('🗓 Working Days Count From Start : $days')
  //       ..writeln('🗒 Remarks: ${t.remarks}')
  //       ..writeln('---------------------------------------\n');
  //   }
  //
  //   final subject = Uri.encodeComponent('Daily Task Report');
  //   final body = Uri.encodeComponent(buffer.toString());
  //   final mailtoLink = 'mailto:$bossEmail?cc=$ccEmail&subject=$subject&body=$body';
  //
  //   try {
  //     final launched = await launchUrlString(
  //       mailtoLink,
  //       mode: LaunchMode.externalApplication,
  //     );
  //     if (!launched) throw 'No email app found';
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text('Could not open email client: $e')),
  //     );
  //   }
  // }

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
      drawer: FutureBuilder<UserInfo?>(
        future: UserStorage.getUserInfo(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();
          final user = snapshot.data!;
          return Drawer(
            child: Column(
              children: [
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: Theme.of(context).brightness == Brightness.dark
                          ? [Colors.grey[900]!, Colors.grey[850]!]
                          : [Colors.indigo.shade700, Colors.blueAccent.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 40),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 45,
                              backgroundColor: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.indigoAccent
                                  : Colors.indigo.shade200,
                              child: const Icon(
                                Icons.person,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.name,
                                    style: const TextStyle(
                                        fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'EIN: ${user.ein}',
                                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                                  ),
                                  Text(
                                    user.workstation,
                                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: const Text('Profile'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserInfoUpdate(onSave: () {
                                setState(() {});
                              }),
                            ),
                          );
                        },
                      ),
                      if (widget.toggleTheme != null)
                        SwitchListTile(
                          secondary: const Icon(Icons.brightness_6),
                          title: Text(_isDarkMode ? 'Dark Mode' : 'Light Mode'),
                          value: _isDarkMode,
                          onChanged: (val) {
                            setState(() {
                              _isDarkMode = val;
                            });
                            widget.toggleTheme?.call();
                          },
                        ),
                      ListTile(
                        leading: const Icon(Icons.exit_to_app, color: Colors.red),
                        title: const Text(
                          'Exit App',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          Navigator.pop(context);
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Exit App'),
                              content: const Text('Are you sure you want to exit the app?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text(
                                    'No',
                                    style: TextStyle(color: Colors.green),
                                  ),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  child: const Text(
                                    'Yes',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            SystemNavigator.pop();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  width: double.infinity,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[850]
                      : Colors.grey[200],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        'App Version: v0.1',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '© 2025 shakti.org.bd',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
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
              child: tl.TaskList(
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
