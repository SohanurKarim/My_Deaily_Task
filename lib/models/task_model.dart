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
