import 'dart:math';

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  factory Task.create({required String title, required String description}) {
    // The timestamp and random suffix keep Dismissible keys stable and unique.
    final id =
        '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    return Task(id: id, title: title, description: description);
  }

  Task copyWith({String? title, String? description, bool? isCompleted}) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'isCompleted': isCompleted,
  };

  factory Task.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final isCompleted = json['isCompleted'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        description is! String ||
        isCompleted is! bool) {
      throw const FormatException('Invalid task data');
    }
    return Task(
      id: id,
      title: title,
      description: description,
      isCompleted: isCompleted,
    );
  }
}
