// class Task {
//   String task;
//   String teamMember;
//   String status;
//   String progress;
//   String remarks;
//   DateTime timestamp;
//
//   Task({
//     required this.task,
//     required this.teamMember,
//     required this.status,
//     required this.progress,
//     required this.remarks,
//     required this.timestamp,
//   });
//
//   Map<String, dynamic> toMap() {
//     return {
//       'task': task,
//       'teamMember': teamMember,
//       'status': status,
//       'progress': progress,
//       'remarks': remarks,
//       'timestamp': timestamp.toIso8601String(),
//     };
//   }
//
//   factory Task.fromMap(Map<String, dynamic> map) {
//     return Task(
//       task: map['task'],
//       teamMember: map['teamMember'],
//       status: map['status'],
//       progress: map['progress'],
//       remarks: map['remarks'],
//       timestamp: DateTime.parse(map['timestamp']),
//     );
//   }
// }
//*************************secnd
// class Task {
//   final String task;
//   final String teamMember;
//   final String status;
//   final String progress;
//   final String remarks;
//   final DateTime timestamp;
//   final DateTime? deadline; // ✅ Added deadline
//
//   Task({
//     required this.task,
//     required this.teamMember,
//     required this.status,
//     required this.progress,
//     required this.remarks,
//     required this.timestamp,
//     this.deadline, // ✅ Added optional deadline
//   });
//
//   // Convert to Map for saving
//   Map<String, dynamic> toMap() {
//     return {
//       'task': task,
//       'teamMember': teamMember,
//       'status': status,
//       'progress': progress,
//       'remarks': remarks,
//       'timestamp': timestamp.toIso8601String(),
//       'deadline': deadline?.toIso8601String(), // ✅ Added
//     };
//   }
//
//   // Convert back from Map
//   factory Task.fromMap(Map<String, dynamic> map) {
//     return Task(
//       task: map['task'] ?? '',
//       teamMember: map['teamMember'] ?? '',
//       status: map['status'] ?? '',
//       progress: map['progress'] ?? '',
//       remarks: map['remarks'] ?? '',
//       timestamp: DateTime.tryParse(map['timestamp'] ?? '') ?? DateTime.now(),
//       deadline: map['deadline'] != null
//           ? DateTime.tryParse(map['deadline'])
//           : null, // ✅ Added
//     );
//   }
// }
class Task {
  String task;
  String teamMember;
  String status;
  String progress;
  String remarks;
  DateTime timestamp;
  DateTime? deadline;
  DateTime? initialDeadline; // <-- Add this

  Task({
    required this.task,
    required this.teamMember,
    required this.status,
    required this.progress,
    required this.remarks,
    required this.timestamp,
    this.deadline,
    this.initialDeadline, // <-- Add this
  });

  Map<String, dynamic> toMap() => {
    'task': task,
    'teamMember': teamMember,
    'status': status,
    'progress': progress,
    'remarks': remarks,
    'timestamp': timestamp.toIso8601String(),
    'deadline': deadline?.toIso8601String(),
    'initialDeadline': initialDeadline?.toIso8601String(),
  };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
    task: map['task'],
    teamMember: map['teamMember'],
    status: map['status'],
    progress: map['progress'],
    remarks: map['remarks'],
    timestamp: DateTime.parse(map['timestamp']),
    deadline: map['deadline'] != null ? DateTime.parse(map['deadline']) : null,
    initialDeadline: map['initialDeadline'] != null ? DateTime.parse(map['initialDeadline']) : null,
  );
}
