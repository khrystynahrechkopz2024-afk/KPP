import 'package:flutter/material.dart';

/// Вкладка нижньої навігації.
class ShellTab {
  const ShellTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.page,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget page;
}

/// Основа головного екрана: нижня панель навігації та вкладки.
/// Стан кожної вкладки зберігається завдяки IndexedStack.
class ShellScaffold extends StatefulWidget {
  const ShellScaffold({super.key, required this.tabs});

  final List<ShellTab> tabs;

  /// Дозволяє екрану всередині оболонки перемкнути вкладку.
  static void openTab(BuildContext context, int index) =>
      context.findAncestorStateOfType<_ShellScaffoldState>()?.select(index);

  @override
  State<ShellScaffold> createState() => _ShellScaffoldState();
}

class _ShellScaffoldState extends State<ShellScaffold> {
  int _index = 0;

  void select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [for (final tab in widget.tabs) tab.page],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: select,
        destinations: [
          for (final tab in widget.tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
