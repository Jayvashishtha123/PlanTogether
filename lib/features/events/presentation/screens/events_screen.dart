import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';
import 'package:plantogether/features/shared/presentation/widgets/app_scaffold.dart';
import 'package:plantogether/features/shared/presentation/widgets/empty_state.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventListControllerProvider);
    final showArchived = ref.watch(showArchivedEventsProvider);

    return AppScaffold(
      currentPath: '/events',
      title: 'Events',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/events/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Event'),
      ),
      body: eventsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load events: $error')),
        data: (events) {
          final filtered = showArchived
              ? events.where((event) => event.isArchived).toList()
              : events.where((event) => !event.isArchived).toList();

          if (filtered.isEmpty) {
            return EmptyState(
              icon: Icons.celebration_rounded,
              title: showArchived ? 'No archived events' : 'No active events',
              subtitle: showArchived
                  ? 'Archive an event to keep your workspace clean.'
                  : 'Start by creating your first planning workspace.',
              action: FilledButton(
                onPressed: () => context.push('/events/new'),
                child: const Text('Create Event'),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    FilterChip(
                      selected: !showArchived,
                      label: const Text('Active'),
                      onSelected: (_) =>
                          ref.read(showArchivedEventsProvider.notifier).state = false,
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: showArchived,
                      label: const Text('Archived'),
                      onSelected: (_) =>
                          ref.read(showArchivedEventsProvider.notifier).state = true,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemBuilder: (context, index) {
                    final event = filtered[index];
                    return _EventCard(event: event);
                  },
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemCount: filtered.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EventCard extends ConsumerWidget {
  const _EventCard({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spentPct = event.budgetGoal == 0 ? 0.0 : (event.totalSpent / event.budgetGoal);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    event.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    final controller = ref.read(eventListControllerProvider.notifier);
                    switch (value) {
                      case 'edit':
                        context.push('/events/${event.id}/edit');
                        break;
                      case 'archive':
                        await controller.archiveEvent(event.id);
                        break;
                      case 'unarchive':
                        await controller.unarchiveEvent(event.id);
                        break;
                      case 'delete':
                        await controller.deleteEvent(event.id);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: event.isArchived ? 'unarchive' : 'archive',
                      child: Text(event.isArchived ? 'Unarchive' : 'Archive'),
                    ),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(event.type.name),
            const SizedBox(height: 6),
            Text(
              '${DateFormat.yMMMd().format(event.startDate)} - ${DateFormat.yMMMd().format(event.endDate)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(value: spentPct.clamp(0, 1)),
            const SizedBox(height: 8),
            Text(
              'Spent ${event.totalSpent.toStringAsFixed(0)} / ${event.budgetGoal.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
