class Todo {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime dueDate;
  final String priority; // 'Low', 'Medium', 'High'
  final String? courseId; // Optional linking to a course

  Todo({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.dueDate,
    this.priority = 'Medium',
    this.courseId,
  });

  Todo copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    String? priority,
    String? courseId,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      courseId: courseId ?? this.courseId,
    );
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dueDate: DateTime.parse(json['dueDate'] as String),
      priority: json['priority'] as String? ?? 'Medium',
      courseId: json['courseId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority,
      if (courseId != null) 'courseId': courseId,
    };
  }
}
