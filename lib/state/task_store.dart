import 'package:flutter/foundation.dart';

import '../models/task.dart';

class TaskStore extends ChangeNotifier {
  TaskStore([Iterable<Task> initial = const []]) : _tasks = [...initial];

  final List<Task> _tasks;

  int get total => _tasks.length;
  int get doneCount => _tasks.where((t) => t.isDone).length;

  List<Task> visible({TaskCategory? category, String query = ''}) {
    final needle = query.trim().toLowerCase();
    return [
      for (final task in _tasks)
        if ((category == null || task.category == category) &&
            task.title.toLowerCase().contains(needle))
          task,
    ];
  }

  /// Completed share, from 0 to 1.
  double progress([TaskCategory? category]) {
    final items = visible(category: category);
    if (items.isEmpty) return 0;
    return items.where((t) => t.isDone).length / items.length;
  }

  void add(String title, TaskCategory category, {bool isToday = true}) {
    final text = title.trim();
    if (text.isEmpty) return;
    _tasks.insert(0, Task(title: text, category: category, isToday: isToday));
    notifyListeners();
  }

  void toggle(Task task) {
    final index = _tasks.indexOf(task);
    if (index < 0) return;
    _tasks[index] = task.toggled();
    notifyListeners();
  }

  /// Removes [task] and returns a callback that puts it back.
  VoidCallback remove(Task task) {
    final index = _tasks.indexOf(task);
    if (index < 0) return () {};
    _tasks.removeAt(index);
    notifyListeners();
    return () {
      _tasks.insert(index.clamp(0, _tasks.length), task);
      notifyListeners();
    };
  }
}
