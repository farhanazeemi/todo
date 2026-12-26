import 'package:material_ui/material_ui.dart';

import 'models/task.dart';
import 'screens/home_screen.dart';
import 'state/task_store.dart';
import 'theme/app_theme.dart';

void main() => runApp(const TodoApp());

class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  ThemeMode _themeMode = ThemeMode.light;

  final _store = TaskStore([
    Task(title: 'Saturday SMIT Classes', category: TaskCategory.business),
    Task(title: 'Sunday SMIT Classes', category: TaskCategory.business, isDone: true),
    Task(title: 'Pay for rent', category: TaskCategory.business, isDone: true),
    Task(title: 'Check emails', category: TaskCategory.business),
    Task(title: 'Khatri Biryani', category: TaskCategory.personal),
    Task(title: 'Dinner with friends', category: TaskCategory.personal),
  ]);

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo App',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: HomeScreen(
        store: _store,
        onDarkModeChanged: (isDark) => setState(
          () => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light,
        ),
      ),
    );
  }
}
