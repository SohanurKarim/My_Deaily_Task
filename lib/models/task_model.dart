class Task {
  String task;
  String teamMember;
  String status;
  String progress;
  String remarks;
  DateTime timestamp;

  Task({
    required this.task,
    required this.teamMember,
    required this.status,
    required this.progress,
    required this.remarks,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'task': task,
      'teamMember': teamMember,
      'status': status,
      'progress': progress,
      'remarks': remarks,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      task: map['task'],
      teamMember: map['teamMember'],
      status: map['status'],
      progress: map['progress'],
      remarks: map['remarks'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
