import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../state/task_store.dart';
import '../theme/app_theme.dart';
import '../widgets/page_body.dart';

class TasksView extends StatefulWidget {
  const TasksView({
    super.key,
    required this.store,
    required this.filter,
    required this.onFilterChanged,
    required this.onDarkModeChanged,
  });

  final TaskStore store;
  final TaskCategory? filter;
  final ValueChanged<TaskCategory?> onFilterChanged;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> {
  final _search = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() => setState(() {
        _isSearching = !_isSearching;
        _search.clear();
      });

  void _delete(Task task) {
    final undo = widget.store.remove(task);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        persist: false,
        content: Text('Removed "${task.title}"'),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final filter = widget.filter;
    final tasks = widget.store.visible(category: filter, query: _search.text);
    final today = tasks.where((t) => t.isToday).toList();
    final later = tasks.where((t) => !t.isToday).toList();

    return PageBody(
      title: "What's up, Farhan!",
      onDarkModeChanged: widget.onDarkModeChanged,
      actions: [
        IconButton(
          tooltip: 'Search',
          icon: Icon(_isSearching ? Icons.close : Icons.search),
          onPressed: _toggleSearch,
        ),
      ],
      children: [
        if (_isSearching)
          TextField(
            controller: _search,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (_) => setState(() {}),
          ),
        const SizedBox(height: 8),
        Row(
          spacing: 12,
          children: [
            for (final category in TaskCategory.values)
              Expanded(
                child: _CategoryCard(
                  category: category,
                  count: widget.store.visible(category: category).length,
                  progress: widget.store.progress(category),
                  selected: filter == category,
                  onTap: () => widget.onFilterChanged(filter == category ? null : category),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _heading(filter == null ? "TODAY'S TASKS" : '${filter.label.toUpperCase()} TASKS'),
        if (tasks.isEmpty) const Center(child: Text('No matching tasks yet.')),
        for (final task in today) _tile(task),
        if (later.isNotEmpty) _heading('LATER'),
        for (final task in later) _tile(task),
      ],
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w600),
        ),
      );

  Widget _tile(Task task) {
    final scheme = Theme.of(context).colorScheme;

    return Dismissible(
      key: task.id,
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _delete(task),
      background: Card(
        color: scheme.errorContainer,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
          ),
        ),
      ),
      child: Card(
        child: CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          checkboxShape: const CircleBorder(),
          side: BorderSide(color: task.category.color(scheme), width: 2),
          value: task.isDone,
          onChanged: (_) => widget.store.toggle(task),
          title: Text(
            task.title,
            style: task.isDone
                ? const TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey)
                : null,
          ),
          subtitle: Text(task.category.label),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.progress,
    required this.selected,
    required this.onTap,
  });

  final TaskCategory category;
  final int count;
  final double progress;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = category.color(Theme.of(context).colorScheme);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: selected ? color : Colors.transparent, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text('$count tasks', style: const TextStyle(fontSize: 12)),
              Text(category.label, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              LinearProgressIndicator(value: progress, color: color, minHeight: 4),
            ],
          ),
        ),
      ),
    );
  }
}
