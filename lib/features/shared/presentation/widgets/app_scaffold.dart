import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.currentPath,
    required this.title,
    required this.body,
    this.floatingActionButton,
    super.key,
  });

  final String currentPath;
  final String title;
  final Widget body;
  final Widget? floatingActionButton;

  static const _tabs = [
    ('/', Icons.dashboard_customize_rounded, 'Dashboard'),
    ('/events', Icons.celebration_rounded, 'Events'),
    ('/tasks', Icons.task_alt_rounded, 'Tasks'),
    ('/budget', Icons.account_balance_wallet_rounded, 'Budget'),
    ('/notes', Icons.notes_rounded, 'Notes'),
  ];

  @override
  Widget build(BuildContext context) {
    final currentIndex = _tabs.indexWhere((tab) => tab.$1 == currentPath);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: body,
        ),
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex < 0 ? 0 : currentIndex,
        destinations: _tabs
            .map(
              (tab) => NavigationDestination(
                icon: Icon(tab.$2),
                label: tab.$3,
              ),
            )
            .toList(),
        onDestinationSelected: (index) {
          final target = _tabs[index].$1;
          if (target != currentPath) {
            context.go(target);
          }
        },
      ),
    );
  }
}
