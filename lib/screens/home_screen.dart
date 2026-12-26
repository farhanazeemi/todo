import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../state/task_store.dart';
import '../theme/app_theme.dart';
import '../widgets/new_task_sheet.dart';
import '../widgets/page_body.dart';
import 'tasks_view.dart';

enum AppPage {
  tasks('Tasks', Icons.check_circle_outline),
  templates('Templates', Icons.description_outlined),
  categories('Categories', Icons.category_outlined),
  analytics('Analytics', Icons.analytics_outlined),
  settings('Settings', Icons.settings_outlined);

  const AppPage(this.label, this.icon);
  final String label;
  final IconData icon;
}

const _templates = [
  'Daily standup & blockers',
  'Review invoices & payouts',
  '30-min gym / mobility session',
  'Evening wind-down & reading',
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.onDarkModeChanged});

  final TaskStore store;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppPage _page = AppPage.tasks;
  TaskCategory? _filter;

  void _newTask({String title = ''}) => showNewTaskSheet(
        context,
        widget.store,
        title: title,
        category: _filter ?? TaskCategory.personal,
      );

  @override
  Widget build(BuildContext context) {
    final showFab = _page == AppPage.tasks || _page == AppPage.categories;

    return Scaffold(
      drawer: _buildDrawer(context),
      floatingActionButton: showFab
          ? FloatingActionButton(
              tooltip: 'New task',
              shape: const CircleBorder(),
              onPressed: _newTask,
              child: const Icon(Icons.add),
            )
          : null,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => _page == AppPage.tasks
              ? TasksView(
                  store: widget.store,
                  filter: _filter,
                  onFilterChanged: (value) => setState(() => _filter = value),
                  onDarkModeChanged: widget.onDarkModeChanged,
                )
              : PageBody(
                  key: ValueKey(_page),
                  title: _page.label,
                  onDarkModeChanged: widget.onDarkModeChanged,
                  children: _pageContent(context),
                ),
        ),
      ),
    );
  }

  List<Widget> _pageContent(BuildContext context) {
    final store = widget.store;
    final scheme = Theme.of(context).colorScheme;

    return switch (_page) {
      AppPage.tasks => const [],
      AppPage.templates => [
          for (final template in _templates)
            Card(
              child: ListTile(
                title: Text(template),
                trailing: FilledButton.tonal(
                  onPressed: () => _newTask(title: template),
                  child: const Text('Use'),
                ),
              ),
            ),
        ],
      AppPage.categories => [
          for (final category in TaskCategory.values)
            Card(
              child: ListTile(
                leading: CircleAvatar(radius: 10, backgroundColor: category.color(scheme)),
                title: Text(category.label),
                subtitle: Text('${store.visible(category: category).length} tasks'),
                onTap: () => setState(() {
                  _filter = category;
                  _page = AppPage.tasks;
                }),
              ),
            ),
        ],
      AppPage.analytics => [
          Card(
            child: ListTile(
              title: const Text('Completion Rate'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text('${store.doneCount} of ${store.total} completed '
                      '(${(store.progress() * 100).round()}%)'),
                  LinearProgressIndicator(value: store.progress(), minHeight: 8),
                ],
              ),
            ),
          ),
        ],
      AppPage.settings => [
          Card(child: DarkModeSwitch(onChanged: widget.onDarkModeChanged)),
        ],
    };
  }

  Widget _buildDrawer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: scheme.primary,
                    child: Icon(Icons.person, size: 30, color: scheme.onPrimary),
                  ),
                  const Text('Farhan Azeemi',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            for (final page in AppPage.values)
              ListTile(
                leading: Icon(page.icon),
                title: Text(page.label),
                selected: _page == page,
                onTap: () {
                  setState(() => _page = page);
                  Navigator.pop(context);
                },
              ),
            const Divider(),
            DarkModeSwitch(onChanged: widget.onDarkModeChanged),
          ],
        ),
      ),
    );
  }
}
