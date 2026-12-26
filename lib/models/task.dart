import 'package:flutter/foundation.dart';

enum TaskCategory {
  business('Business'),
  personal('Personal');

  const TaskCategory(this.label);
  final String label;
}

@immutable
class Task {
  Task({
    required this.title,
    required this.category,
    this.isToday = true,
    this.isDone = false,
    Key? id,
  }) : id = id ?? UniqueKey();

  final Key id;
  final String title;
  final TaskCategory category;
  final bool isToday;
  final bool isDone;

  Task toggled() => Task(
        id: id,
        title: title,
        category: category,
        isToday: isToday,
        isDone: !isDone,
      );
}
