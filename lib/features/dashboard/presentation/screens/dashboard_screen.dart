import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';
import 'package:plantogether/features/shared/presentation/widgets/app_scaffold.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(activeEventsProvider);
    final analytics = ref.watch(analyticsProvider);
    final currency = NumberFormat.compactCurrency(symbol: '\$');

    return AppScaffold(
      currentPath: '/',
      title: 'PlanTogether',
      body: RefreshIndicator(
        onRefresh: () => ref.read(eventListControllerProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            _HeroCard(
              title: 'Event Command Center',
              subtitle:
                  'Track tasks, budgets, and milestones for trips, weddings, team outings, and more.',
              actionLabel: 'Create Event',
              onTap: () => context.push('/events/new'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _MetricCard(
                  title: 'Active Events',
                  value: analytics.activeEvents.toString(),
                  icon: Icons.celebration_rounded,
                ),
                _MetricCard(
                  title: 'Task Completion',
                  value: '${(analytics.taskCompletionRate * 100).toStringAsFixed(0)}%',
                  icon: Icons.task_alt_rounded,
                ),
                _MetricCard(
                  title: 'Budget Utilization',
                  value:
                      '${(analytics.budgetUtilization * 100).toStringAsFixed(0)}%',
                  icon: Icons.pie_chart_rounded,
                ),
                _MetricCard(
                  title: 'Total Spend',
                  value: currency.format(analytics.totalSpent),
                  icon: Icons.account_balance_wallet_rounded,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Upcoming Timeline',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            if (events.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No events yet. Create one to see timeline activity.'),
                ),
              )
            else
              ...events.take(3).map(
                (event) => Card(
                  child: ListTile(
                    title: Text(event.name),
                    subtitle: Text(
                      '${DateFormat.yMMMd().format(event.startDate)} - ${DateFormat.yMMMd().format(event.endDate)}',
                    ),
                    trailing: Text(
                      '${event.tasks.length} tasks',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0E9F6E), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 18),
            FilledButton.tonal(
              onPressed: onTap,
              style: FilledButton.styleFrom(backgroundColor: Colors.white),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 44) / 2;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(radius: 18, child: Icon(icon)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
