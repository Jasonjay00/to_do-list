class Task {
  String content;
  DateTime timestamp;
  bool done;

  Task({required this.content, required this.timestamp, this.done = false});

  Map<String, dynamic> toMap() => {
        'content': content,
        'timestamp': timestamp.toIso8601String(),
        'done': done,
      };

  factory Task.fromMap(Map map) => Task(
        content: map['content'],
        timestamp: DateTime.parse(map['timestamp']),
        done: map['done'],
      );
}
