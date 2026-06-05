import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:plantogether/features/events/domain/entities/event.dart';
import 'package:plantogether/features/events/presentation/providers/event_providers.dart';
import 'package:plantogether/features/shared/presentation/widgets/app_scaffold.dart';
import 'package:plantogether/features/shared/presentation/widgets/empty_state.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analytics = ref.watch(analyticsProvider);
    final formatter = NumberFormat.compactCurrency(symbol: '\$');

    return AppScaffold(
      currentPath: '/budget',
      title: 'Budget Dashboard',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _SummaryTile(
                title: 'Budget Goal',
                value: formatter.format(analytics.totalBudget),
              ),
              _SummaryTile(
                title: 'Total Spent',
                value: formatter.format(analytics.totalSpent),
              ),
              _SummaryTile(
                title: 'Remaining',
                value: formatter.format(analytics.totalBudget - analytics.totalSpent),
              ),
              _SummaryTile(
                title: 'Utilization',
                value: '${(analytics.budgetUtilization * 100).toStringAsFixed(0)}%',
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (analytics.expenseBreakdown.isEmpty)
            const EmptyState(
              icon: Icons.pie_chart_outline_rounded,
              title: 'No expenses yet',
              subtitle: 'Add expenses to view category-wise spending insights.',
            )
          else
            SizedBox(
              height: 280,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 58,
                  sections: _buildSections(analytics.expenseBreakdown),
                ),
              ),
            ),
          const SizedBox(height: 12),
          ...analytics.expenseBreakdown.entries.map(
            (entry) => Card(
              child: ListTile(
                title: Text(entry.key.name),
                trailing: Text(formatter.format(entry.value)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(Map<ExpenseCategory, double> values) {
    const colors = [
      Color(0xFF0EA5E9),
      Color(0xFFF97316),
      Color(0xFF22C55E),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
      Color(0xFFEAB308),
      Color(0xFF06B6D4),
    ];

    final entries = values.entries.toList();
    return List.generate(entries.length, (index) {
      final item = entries[index];
      return PieChartSectionData(
        color: colors[index % colors.length],
        value: item.value,
        title: item.key.name,
        radius: 72,
        titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      );
    });
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 44) / 2;
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
      ),
    );
  }
}
