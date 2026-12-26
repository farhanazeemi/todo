import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../state/task_store.dart';

Future<void> showNewTaskSheet(
  BuildContext context,
  TaskStore store, {
  String title = '',
  TaskCategory category = TaskCategory.personal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _NewTaskSheet(store: store, title: title, category: category),
  );
}

class _NewTaskSheet extends StatefulWidget {
  const _NewTaskSheet({required this.store, required this.title, required this.category});

  final TaskStore store;
  final String title;
  final TaskCategory category;

  @override
  State<_NewTaskSheet> createState() => _NewTaskSheetState();
}

class _NewTaskSheetState extends State<_NewTaskSheet> {
  late final _controller = TextEditingController(text: widget.title);
  late TaskCategory _category = widget.category;
  bool _isToday = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.trim().isEmpty) return;
    widget.store.add(_controller.text, _category, isToday: _isToday);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 20, 24, bottomInset + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            style: const TextStyle(fontSize: 20),
            decoration: const InputDecoration(
              hintText: 'Enter new task',
              border: InputBorder.none,
            ),
            onSubmitted: (_) => _submit(),
          ),
          Wrap(
            spacing: 10,
            children: [
              FilterChip(
                label: Text(_isToday ? 'Today' : 'Later'),
                selected: _isToday,
                onSelected: (value) => setState(() => _isToday = value),
              ),
              for (final category in TaskCategory.values)
                ChoiceChip(
                  label: Text(category.label),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 22),
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, value, _) => FilledButton.icon(
              onPressed: value.text.trim().isEmpty ? null : _submit,
              icon: const Icon(Icons.keyboard_arrow_up),
              label: const Text('New task'),
            ),
          ),
        ],
      ),
    );
  }
}
