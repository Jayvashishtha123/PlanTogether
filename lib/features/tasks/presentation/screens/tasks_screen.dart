import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';
import 'package:plantogether/features/shared/presentation/widgets/app_scaffold.dart';
import 'package:plantogether/features/shared/presentation/widgets/empty_state.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(activeEventsProvider);
    final tasks = events.expand((event) => event.tasks.map((task) => (event, task))).toList()
      ..sort((a, b) {
        final left = a.$2.dueDate ?? DateTime(2500);
        final right = b.$2.dueDate ?? DateTime(2500);
        return left.compareTo(right);
      });

    final completed = tasks.where((item) => item.$2.status == TaskStatus.completed).length;

    return AppScaffold(
      currentPath: '/tasks',
      title: 'Tasks',
      body: tasks.isEmpty
          ? const EmptyState(
              icon: Icons.task_alt_rounded,
              title: 'No tasks yet',
              subtitle: 'Create tasks inside events to track work progress.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: const Text('Task Completion Rate'),
                    subtitle: Text('$completed of ${tasks.length} completed'),
                    trailing: Text(
                      '${((completed / tasks.length) * 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...tasks.map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.$2.title),
                      subtitle: Text(
                        '${item.$1.name} • ${item.$2.priority.name} • ${item.$2.status.name}',
                      ),
                      trailing: item.$2.dueDate == null
                          ? const Text('No due')
                          : Text(DateFormat.MMMd().format(item.$2.dueDate!)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
