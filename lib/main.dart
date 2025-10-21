// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher_string.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       title: 'Daily Task Tracker',
//       debugShowCheckedModeBanner: false,
//       home: TaskHomePage(),
//     );
//   }
// }
//
// class TaskHomePage extends StatefulWidget {
//   const TaskHomePage({super.key});
//
//   @override
//   State<TaskHomePage> createState() => _TaskHomePageState();
// }
//
// class _TaskHomePageState extends State<TaskHomePage> {
//   final _formKey = GlobalKey<FormState>();
//   final _taskController = TextEditingController();
//   final _teamMemberController = TextEditingController();
//   final _statusController = TextEditingController();
//   final _remarksController = TextEditingController();
//   final _searchController = TextEditingController();
//
//   String _selectedProgress = 'Not Started';
//   List<Map<String, dynamic>> _taskList = [];
//   List<Map<String, dynamic>> _filteredTaskList = [];
//   List<bool> _selectedTasks = [];
//
//   final List<String> progressOptions = ['Not Started', 'In Progress', 'Completed'];
//   final String bossEmail = 'msrahman@shakti.org.bd';
//   final String ccEmail = 'mzrahman@shakti.org.bd';
//
//   @override
//   void initState() {
//     super.initState();
//     _loadTasks();
//     _searchController.addListener(_filterTasks);
//   }
//
//   void _filterTasks() {
//     final query = _searchController.text.toLowerCase();
//     setState(() {
//       _filteredTaskList = _taskList
//           .where((t) =>
//       t['task'].toLowerCase().contains(query) ||
//           t['teamMember'].toLowerCase().contains(query) ||
//           t['remarks'].toLowerCase().contains(query))
//           .toList();
//     });
//   }
//
//   Future<void> _loadTasks() async {
//     final prefs = await SharedPreferences.getInstance();
//     final String? data = prefs.getString('taskList');
//     if (data != null) {
//       final loaded = List<Map<String, dynamic>>.from(json.decode(data));
//       for (var t in loaded) {
//         if (!progressOptions.contains(t['progress'])) {
//           t['progress'] = progressOptions[0];
//         }
//       }
//       setState(() {
//         _taskList = loaded;
//         _selectedTasks = List<bool>.filled(_taskList.length, false, growable: true);
//         _filteredTaskList = List<Map<String, dynamic>>.from(_taskList);
//       });
//     }
//   }
//
//   Future<void> _saveTasks() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('taskList', json.encode(_taskList));
//     _filterTasks();
//   }
//
//   void _clearForm() {
//     _taskController.clear();
//     _teamMemberController.clear();
//     _statusController.clear();
//     _remarksController.clear();
//     _selectedProgress = progressOptions[0];
//   }
//
//   void _addTask() {
//     if (!_formKey.currentState!.validate()) return;
//
//     final newTask = {
//       'task': _taskController.text,
//       'teamMember': _teamMemberController.text,
//       'status': _statusController.text,
//       'progress': _selectedProgress,
//       'remarks': _remarksController.text,
//       'timestamp': DateTime.now().toString(),
//     };
//
//     setState(() {
//       _taskList.add(newTask);
//       _selectedTasks.add(false);
//     });
//
//     _saveTasks();
//     _clearForm();
//   }
//
//   Future<void> _updateTask(int index) async {
//     final task = _taskList[index];
//
//     _taskController.text = task['task'];
//     _teamMemberController.text = task['teamMember'];
//     _statusController.text = task['status'];
//     _remarksController.text = task['remarks'];
//     _selectedProgress = task['progress'];
//
//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Update Task'),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               _buildTextField(_taskController, 'Task Name'),
//               const SizedBox(height: 10),
//               _buildTextField(_teamMemberController, 'Team Member'),
//               const SizedBox(height: 10),
//               _buildTextField(_statusController, 'Work Status (%)',
//                   keyboardType: TextInputType.number),
//               const SizedBox(height: 10),
//               DropdownButtonFormField<String>(
//                 value: _selectedProgress,
//                 items: progressOptions
//                     .map((p) => DropdownMenuItem(value: p, child: Text(p)))
//                     .toList(),
//                 onChanged: (val) => setState(() => _selectedProgress = val!),
//                 decoration: const InputDecoration(
//                     labelText: 'Progress', border: OutlineInputBorder()),
//               ),
//               const SizedBox(height: 10),
//               _buildTextField(_remarksController, 'Remarks', maxLines: 2),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.of(ctx).pop(),
//               child: const Text('Cancel')),
//           ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _taskList[index] = {
//                   'task': _taskController.text,
//                   'teamMember': _teamMemberController.text,
//                   'status': _statusController.text,
//                   'progress': _selectedProgress,
//                   'remarks': _remarksController.text,
//                   'timestamp': task['timestamp'],
//                 };
//               });
//               _saveTasks();
//               Navigator.of(ctx).pop();
//               _clearForm();
//             },
//             child: const Text('Update'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // void _deleteTask(int index) {
//   //   setState(() {
//   //     _taskList.removeAt(index);
//   //     _selectedTasks.removeAt(index);
//   //   });
//   //   _saveTasks();
//   // }
//   void _deleteTask(int index) {
//     if (_taskList.isNotEmpty && index >= 0 && index < _taskList.length) {
//       setState(() {
//         _taskList.removeAt(index);
//         _selectedTasks.removeAt(index);
//       });
//       _saveTasks();
//     }
//   }
//
//   Future<void> _clearAllTasks() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove('taskList');
//     setState(() {
//       _taskList.clear();
//       _filteredTaskList.clear();
//       _selectedTasks.clear();
//     });
//   }
//
//   void _deleteSelectedTasks() {
//     final indices = <int>[];
//     for (int i = 0; i < _selectedTasks.length; i++) {
//       if (_selectedTasks[i]) indices.add(i);
//     }
//     if (indices.isEmpty) return;
//
//     setState(() {
//       indices.sort((a, b) => b.compareTo(a)); // Delete from end to avoid index shift
//       for (var i in indices) {
//         _taskList.removeAt(i);
//         _selectedTasks.removeAt(i);
//       }
//     });
//     _saveTasks();
//   }
//
//   void _sortTasks(String by) {
//     setState(() {
//       switch (by) {
//         case 'Progress':
//           _taskList.sort((a, b) => a['progress'].compareTo(b['progress']));
//           break;
//         case 'Status':
//           _taskList.sort((a, b) =>
//               (double.tryParse(a['status']) ?? 0)
//                   .compareTo(double.tryParse(b['status']) ?? 0));
//           break;
//         case 'Days':
//           _taskList.sort((a, b) =>
//               DateTime.parse(a['timestamp'])
//                   .compareTo(DateTime.parse(b['timestamp'])));
//           break;
//       }
//     });
//     _saveTasks();
//   }
//
//   Future<void> _sendMail() async {
//     final selected = <int>[];
//     for (int i = 0; i < _selectedTasks.length; i++) {
//       if (_selectedTasks[i]) selected.add(i);
//     }
//     if (selected.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Select at least one task!')));
//       return;
//     }
//
//     String body = '';
//     for (var i in selected) {
//       final t = _taskList[i];
//       final days =
//           DateTime.now().difference(DateTime.parse(t['timestamp'])).inDays;
//       body += '''
// 🕒 Date: ${DateTime.parse(t['timestamp']).toLocal()}
// 📋 Task: ${t['task']}
// 👥 Team Member: ${t['teamMember']}
// 📈 Work Status: ${t['status']}
// ✅ Progress: ${t['progress']}
// 🗓 Days: $days
// 🗒 Remarks: ${t['remarks']}
//
// ---------------------------------------
// ''';
//     }
//
//     final subject =
//     Uri.encodeComponent('Daily Task Report - ${DateTime.now().toLocal()}');
//     final encodedBody = Uri.encodeComponent(body);
//     final mailtoLink =
//         'mailto:$bossEmail?cc=$ccEmail&subject=$subject&body=$encodedBody';
//
//     try {
//       final launched = await launchUrlString(mailtoLink,
//           mode: LaunchMode.externalApplication);
//       if (!launched) throw 'No email app found';
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Could not open email client: $e')));
//     }
//   }
//
//   Widget _buildTextField(TextEditingController controller, String label,
//       {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
//     return TextFormField(
//       controller: controller,
//       maxLines: maxLines,
//       keyboardType: keyboardType,
//       decoration:
//       InputDecoration(labelText: label, border: OutlineInputBorder()),
//       validator: (v) => (v == null || v.isEmpty) ? 'Enter $label' : null,
//     );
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
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Card(
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               elevation: 4,
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   children: [
//                     _buildForm(),
//                     const SizedBox(height: 10),
//                     TextFormField(
//                       controller: _searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Search task, team, remarks...',
//                         prefixIcon: const Icon(Icons.search),
//                         border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           ElevatedButton(
//                             onPressed: () => _sortTasks('Progress'),
//                             child: const Text('Sort by Progress'),
//                           ),
//                           const SizedBox(width: 8),
//                           ElevatedButton(
//                             onPressed: () => _sortTasks('Status'),
//                             child: const Text('Sort by Status'),
//                           ),
//                           const SizedBox(width: 8),
//                           ElevatedButton(
//                             onPressed: () => _sortTasks('Days'),
//                             child: const Text('Sort by Days'),
//                           ),
//                           const SizedBox(width: 8),
//                           ElevatedButton(
//                             onPressed: _deleteSelectedTasks,
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
//                             child: const Text('Delete Selected'),
//                           ),
//                         ],
//                       ),
//                     )
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 10),
//             Expanded(child: _buildTaskList()),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildForm() {
//     return Form(
//       key: _formKey,
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(child: _buildTextField(_taskController, 'Task Name')),
//               const SizedBox(width: 10),
//               Expanded(child: _buildTextField(_teamMemberController, 'Team Member')),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                   child: _buildTextField(_statusController, 'Work Status (%)',
//                       keyboardType: TextInputType.number)),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: DropdownButtonFormField<String>(
//                   value: _selectedProgress,
//                   items: progressOptions
//                       .map((p) => DropdownMenuItem(value: p, child: Text(p)))
//                       .toList(),
//                   onChanged: (val) => setState(() => _selectedProgress = val!),
//                   decoration: const InputDecoration(
//                       labelText: 'Progress', border: OutlineInputBorder()),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildTextField(_remarksController, 'Remarks', maxLines: 2),
//           const SizedBox(height: 10),
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               onPressed: _addTask,
//               icon: const Icon(Icons.add),
//               label: const Text('Add Task'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green, // set button color
//                 foregroundColor: Colors.white, // optional: text & icon color
//                 padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(25),
//                 ),
//               ),
//             ),
//             // ElevatedButton.icon(
//             //   onPressed: _addTask,
//             //   icon: const Icon(Icons.add),
//             //   label: const Text('Add Task'),
//             //
//             // ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTaskList() {
//     if (_filteredTaskList.isEmpty) {
//       return const Center(
//           child: Text('No tasks found.',
//               style: TextStyle(fontSize: 16, color: Colors.grey)));
//     }
//
//     return ListView.builder(
//       itemCount: _filteredTaskList.length,
//       itemBuilder: (context, index) {
//         final t = _filteredTaskList[index];
//         final originalIndex = _taskList.indexOf(t);
//
//         final days = DateTime.now().difference(DateTime.parse(t['timestamp'])).inDays;
//
//         Color progressColor;
//         double progressPercent;
//         switch (t['progress']) {
//           case 'Completed':
//             progressColor = Colors.green;
//             progressPercent = 1.0;
//             break;
//           case 'In Progress':
//             progressColor = Colors.orange;
//             progressPercent = (double.tryParse(t['status']) ?? 0) / 100.0;
//             break;
//           default:
//             progressColor = Colors.grey;
//             progressPercent = 0.0;
//         }
//
//         String initials = t['teamMember']
//             .toString()
//             .split(' ')
//             .map((e) => e.isNotEmpty ? e[0] : '')
//             .take(2)
//             .join()
//             .toUpperCase();
//
//         return Card(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           elevation: 3,
//           margin: const EdgeInsets.symmetric(vertical: 6),
//           child: InkWell(
//             borderRadius: BorderRadius.circular(12),
//             onTap: () => _updateTask(originalIndex),
//             child: Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Row(
//                 children: [
//                   // Checkbox(
//                   //   value: originalIndex < _selectedTasks.length
//                   //       ? _selectedTasks[originalIndex]
//                   //       : false,
//                   //   onChanged: (val) {
//                   //     if (originalIndex < _selectedTasks.length) {
//                   //       setState(() {
//                   //         _selectedTasks[originalIndex] = val ?? false;
//                   //       });
//                   //     }
//                   //   },
//                   // ),
//                   Checkbox(
//                     value: index < _selectedTasks.length ? _selectedTasks[index] : false,
//                     onChanged: (val) {
//                       if (index < _selectedTasks.length) {
//                         setState(() {
//                           _selectedTasks[index] = val ?? false;
//                         });
//                       }
//                     },
//                   ),
//
//                   const SizedBox(width: 8),
//                   CircleAvatar(
//                     radius: 20,
//                     backgroundColor: Colors.blue.shade200,
//                     child: Text(
//                       initials,
//                       style: const TextStyle(
//                           fontWeight: FontWeight.bold, color: Colors.white),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           t['task'],
//                           style: const TextStyle(
//                               fontSize: 16, fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 4),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: LinearProgressIndicator(
//                                 value: progressPercent,
//                                 color: progressColor,
//                                 backgroundColor: Colors.grey.shade300,
//                                 minHeight: 6,
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Text('${t['status']}%'),
//                           ],
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Team: ${t['teamMember']} • Days: $days',
//                           style:
//                           TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                         ),
//                         if (t['remarks'].toString().isNotEmpty)
//                           Padding(
//                             padding: const EdgeInsets.only(top: 4),
//                             child: Text(
//                               'Remarks: ${t['remarks']}',
//                               style: TextStyle(
//                                   fontSize: 12, color: Colors.grey.shade700),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
//                     onPressed: () => _deleteTask(originalIndex),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
//
// import 'package:flutter/material.dart';
// import 'pages/task_home_page.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return const MaterialApp(
//       title: 'Daily Task Tracker',
//       debugShowCheckedModeBanner: false,
//       home: TaskHomePage(),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'pages/splash_screen.dart';
import 'pages/task_home_page.dart';
import 'utils/user_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Check if user info exists
  final hasUserInfo = await UserStorage.hasUserInfo();

  // Initialize local notifications
  final notifications = FlutterLocalNotificationsPlugin();
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  );
  await notifications.initialize(settings);

  // Run app
  runApp(MyApp(showSplash: !hasUserInfo));
}

class MyApp extends StatefulWidget {
  final bool showSplash;
  const MyApp({super.key, this.showSplash = true}); // default = true

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Task Tracker',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: widget.showSplash
          ? SplashScreen(onSetupComplete: () => setState(() {}))
          : TaskHomePage(toggleTheme: toggleTheme),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'pages/splash_screen.dart';
// import 'pages/task_home_page.dart';
// import 'pages/user_info_page.dart';
// import 'utils/user_storage.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Check if user info exists
//   final hasUserInfo = await UserStorage.hasUserInfo();
//
//   // Initialize local notifications
//   final notifications = FlutterLocalNotificationsPlugin();
//   const settings = InitializationSettings(
//     android: AndroidInitializationSettings('@mipmap/ic_launcher'),
//   );
//   await notifications.initialize(settings);
//
//   runApp(MyApp(hasUserInfo: hasUserInfo, notifications: notifications));
// }
//
// class MyApp extends StatefulWidget {
//   final bool hasUserInfo;
//   final FlutterLocalNotificationsPlugin notifications;
//   const MyApp({super.key, required this.hasUserInfo, required this.notifications});
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
// class _MyAppState extends State<MyApp> {
//   ThemeMode _themeMode = ThemeMode.light;
//
//   void toggleTheme() {
//     setState(() {
//       _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Daily Task Tracker',
//       debugShowCheckedModeBanner: false,
//       themeMode: _themeMode,
//       theme: ThemeData.light(),
//       darkTheme: ThemeData.dark(),
//       home: SplashScreen(
//         onSetupComplete: () async {
//           if (!widget.hasUserInfo) {
//             // First-time: go to user registration
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => UserInfoPage(
//                   onSave: () async {
//                     // Here you can request notification permission if needed
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => TaskHomePage(toggleTheme: toggleTheme),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             );
//           } else {
//             // Already registered: go straight to TaskHomePage
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => TaskHomePage(toggleTheme: toggleTheme),
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }
// }

