import 'package:material_ui/material_ui.dart';

/// Shared header and scrolling layout for every page.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.title,
    required this.onDarkModeChanged,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final ValueChanged<bool> onDarkModeChanged;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Menu',
              icon: const Icon(Icons.drag_handle),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
            const Spacer(),
            ...actions,
            IconButton(
              tooltip: 'Toggle theme',
              icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              onPressed: () => onDarkModeChanged(!isDark),
            ),
          ],
        ),
        Text(title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

class DarkModeSwitch extends StatelessWidget {
  const DarkModeSwitch({super.key, required this.onChanged});

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SwitchListTile(
      secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
      title: const Text('Dark Mode'),
      subtitle: Text(isDark ? 'Alternate Mint Dark' : 'Mint Day'),
      value: isDark,
      onChanged: onChanged,
    );
  }
}
