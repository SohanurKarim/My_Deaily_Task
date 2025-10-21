//************************This main code*****************
// import 'package:flutter/material.dart';
// import '../models/task_model.dart';
//
// class TaskForm extends StatefulWidget {
//   final Function(Task) addTaskCallback;
//   final Function(String) sortTaskCallback;
//   final VoidCallback deleteSelectedCallback;
//   final TextEditingController searchController;
//
//   const TaskForm({
//     super.key,
//     required this.addTaskCallback,
//     required this.sortTaskCallback,
//     required this.deleteSelectedCallback,
//     required this.searchController,
//   });
//
//   @override
//   State<TaskForm> createState() => _TaskFormState();
// }
//
// class _TaskFormState extends State<TaskForm> {
//   final _formKey = GlobalKey<FormState>();
//   final _taskController = TextEditingController();
//   final _teamMemberController = TextEditingController();
//   final _statusController = TextEditingController();
//   final _remarksController = TextEditingController();
//
//   String _selectedProgress = 'Not Started';
//   final List<String> progressOptions = ['Not Started', 'In Progress', 'Completed'];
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
//     final newTask = Task(
//       task: _taskController.text,
//       teamMember: _teamMemberController.text,
//       status: _statusController.text,
//       progress: _selectedProgress,
//       remarks: _remarksController.text,
//       timestamp: DateTime.now(),
//     );
//
//     widget.addTaskCallback(newTask);
//     _clearForm();
//   }
//
//   Widget _buildTextField(TextEditingController controller, String label,
//       {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
//     return TextFormField(
//       controller: controller,
//       maxLines: maxLines,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
//       validator: (v) => (v == null || v.isEmpty) ? 'Enter $label' : null,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(child: _buildTextField(_taskController, 'Task Name')),
//                       const SizedBox(width: 10),
//                       Expanded(child: _buildTextField(_teamMemberController, 'Team Member')),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildTextField(
//                           _statusController,
//                           'Work Status (%)',
//                           keyboardType: TextInputType.number,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: DropdownButtonFormField<String>(
//                           value: _selectedProgress,
//                           items: progressOptions
//                               .map((p) => DropdownMenuItem(value: p, child: Text(p)))
//                               .toList(),
//                           onChanged: (val) => setState(() => _selectedProgress = val!),
//                           decoration: const InputDecoration(
//                             labelText: 'Progress',
//                             border: OutlineInputBorder(),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   _buildTextField(_remarksController, 'Remarks', maxLines: 2),
//                   const SizedBox(height: 10),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: _addTask,
//                       icon: const Icon(Icons.add),
//                       label: const Text('Add Task'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(25),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 10),
//             TextFormField(
//               controller: widget.searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search task, team, remarks...',
//                 prefixIcon: const Icon(Icons.search),
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//             ),
//             const SizedBox(height: 10),
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   ElevatedButton(
//                     onPressed: () => widget.sortTaskCallback('Progress'),
//                     child: const Text('Sort by Progress'),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton(
//                     onPressed: () => widget.sortTaskCallback('Status'),
//                     child: const Text('Sort by Status'),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton(
//                     onPressed: () => widget.sortTaskCallback('Days'),
//                     child: const Text('Sort by Days'),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton(
//                     onPressed: widget.deleteSelectedCallback,
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
//                     child: const Text('Delete Selected'),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

//************************This main code end*****************

import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskForm extends StatefulWidget {
  final Function(Task) addTaskCallback;
  final Function(String) sortTaskCallback;
  final VoidCallback deleteSelectedCallback;
  final TextEditingController searchController;

  const TaskForm({
    super.key,
    required this.addTaskCallback,
    required this.sortTaskCallback,
    required this.deleteSelectedCallback,
    required this.searchController,
  });

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _formKey = GlobalKey<FormState>();
  final _taskController = TextEditingController();
  final _teamMemberController = TextEditingController();
  final _statusController = TextEditingController();
  final _remarksController = TextEditingController();

  String _selectedProgress = 'Not Started';
  final List<String> progressOptions = ['Not Started', 'In Progress', 'Completed'];

  DateTime? _selectedDeadline;

  void _clearForm() {
    _taskController.clear();
    _teamMemberController.clear();
    _statusController.clear();
    _remarksController.clear();
    _selectedProgress = progressOptions[0];
    _selectedDeadline = null;
  }

  void _addTask() {
    if (!_formKey.currentState!.validate()) return;

    final newTask = Task(
      task: _taskController.text,
      teamMember: _teamMemberController.text,
      status: _statusController.text,
      progress: _selectedProgress,
      remarks: _remarksController.text,
      deadline: _selectedDeadline,
      timestamp: DateTime.now(),
    );

    widget.addTaskCallback(newTask);
    _clearForm();
  }

  Future<void> _pickDeadline() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDeadline = picked;
      });
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Enter $label' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Task & Team Member
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_taskController, 'Task Name')),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTextField(_teamMemberController, 'Team Member')),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Status & Progress
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          _statusController,
                          'Work Status (%)',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedProgress,
                          items: progressOptions
                              .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedProgress = val!),
                          decoration: const InputDecoration(
                            labelText: 'Progress',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Deadline
                  TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Deadline',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: _pickDeadline,
                      ),
                    ),
                    controller: TextEditingController(
                      text: _selectedDeadline != null
                          ? "${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}"
                          : '',
                    ),
                    validator: (_) =>
                    (_selectedDeadline == null) ? 'Select a deadline' : null,
                  ),
                  const SizedBox(height: 10),

                  // Remarks
                  _buildTextField(_remarksController, 'Remarks', maxLines: 2),
                  const SizedBox(height: 10),

                  // Add Task Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Task'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Search
            TextFormField(
              controller: widget.searchController,
              decoration: InputDecoration(
                hintText: 'Search task, team, remarks...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),

            // Sort & Delete Buttons
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () => widget.sortTaskCallback('Progress'),
                    child: const Text('Sort by Progress'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => widget.sortTaskCallback('Status'),
                    child: const Text('Sort by Status'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => widget.sortTaskCallback('Days'),
                    child: const Text('Sort by Days'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: widget.deleteSelectedCallback,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text('Delete Selected'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

