class Task {
  final String id;
  final String title;
  final String description;
  final String deadline;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.deadline,
    this.isCompleted = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'].toString(),
      title: json['title'] ?? 'Tanpa Judul',
      description: json['description'] ?? '',
      deadline: json['deadline'] ?? '',
      isCompleted: json['is_completed'] == 1 || json['is_completed'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline,
      'is_completed': isCompleted ? 1 : 0,
    };
  }
}
