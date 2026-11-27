import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/habit_catalog.dart';
import '../../../data/models/statistics.dart';
import '../../../providers/habits_provider.dart';
import '../../../providers/logs_provider.dart';
import '../../../providers/stats_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  int _range = 0;

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsProvider);
    final logsAsync = ref.watch(logsProvider);

    if (habitsAsync.isLoading || logsAsync.isLoading) {
      return const Scaffold(
        body: AppLoading(message: 'Crunching your numbers...'),
      );
    }
    if (habitsAsync.hasError || logsAsync.hasError) {
      return Scaffold(
        body: AppError(
          message: habitsAsync.error?.toString() ?? AppStrings.somethingWrong,
          onRetry: () {
            ref.invalidate(habitsProvider);
            ref.invalidate(logsProvider);
          },
        ),
      );
    }

    final stats = ref.watch(statsProvider);
    final data = _range == 0 ? stats.weekly : stats.monthly;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.statistics),
        actions: <Widget>[
          IconButton(
            tooltip: 'Achievements',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.go('/achievements'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(habitsProvider);
          ref.invalidate(logsProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.md,
            AppSpacing.pagePadding,
            100,
          ),
          children: <Widget>[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.7,
              children: <Widget>[
                StatTile(
                  icon: Icons.check_circle_rounded,
                  label: 'Total completions',
                  value: '${stats.totalCompletions}',
                ),
                StatTile(
                  icon: Icons.local_fire_department_rounded,
                  label: 'Current streak',
                  value: '${stats.currentStreak}',
                ),
                StatTile(
                  icon: Icons.percent_rounded,
                  label: 'Completion rate',
                  value: '${(stats.overallCompletionRate * 100).round()}%',
                ),
                StatTile(
                  icon: Icons.insights_rounded,
                  label: 'Consistency score',
                  value: '${(stats.consistencyScore * 100).round()}',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Completion trend',
              subtitle: _range == 0
                  ? 'Your last 7 days at a glance'
                  : 'Your last 30 days at a glance',
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: <Widget>[
                Expanded(
                  child: SegmentedButton<int>(
                    segments: const <ButtonSegment<int>>[
                      ButtonSegment(value: 0, label: Text('Week')),
                      ButtonSegment(value: 1, label: Text('Month')),
                    ],
                    selected: <int>{_range},
                    onSelectionChanged: (selection) {
                      setState(() => _range = selection.first);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: data.every((item) => item.rate == 0)
                  ? SizedBox(
                      height: 180,
                      child: Center(
                        child: Text(
                          'No activity in this range yet.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                      ),
                    )
                  : SizedBox(
                      height: 220,
                      child: _CompletionLineChart(data: data, color: accent),
                    ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Daily completions',
              subtitle: 'A closer look at the last 7 days',
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SizedBox(
                height: 200,
                child: _DailyBarChart(data: stats.daily, color: accent),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Your strongest habits',
              subtitle: 'Built on consistency',
            ),
            const SizedBox(height: AppSpacing.md),
            if (stats.bestHabits.isEmpty)
              _EmptyHint(text: 'Complete a habit to see your best performers.')
            else
              ...stats.bestHabits
                  .take(5)
                  .map(
                    (insight) => _InsightRow(insight: insight, positive: true),
                  ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Needs attention',
              subtitle: 'A little care can restart a streak',
            ),
            const SizedBox(height: AppSpacing.md),
            if (stats.missedHabits.isEmpty)
              _EmptyHint(text: 'Nothing needs attention right now. Great work!')
            else
              ...stats.missedHabits
                  .take(5)
                  .map(
                    (insight) => _InsightRow(insight: insight, positive: false),
                  ),
          ],
        ),
      ),
    );
  }
}

class _CompletionLineChart extends StatelessWidget {
  const _CompletionLineChart({required this.data, required this.color});

  final List<DailyProgress> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < data.length; i++)
        FlSpot(i.toDouble(), (data[i].rate * 100).clamp(0.0, 100.0).toDouble()),
    ];
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Theme.of(
              context,
            ).colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 34,
              getTitlesWidget: (value, meta) => Text(
                '${value.round()}%',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                final label = data.length <= 7
                    ? HabitCatalog.weekdayLabel(data[index].date.weekday)
                    : '${data[index].date.day}';
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: <LineChartBarData>[
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: color,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 3,
                color: color,
                strokeWidth: 2,
                strokeColor: Theme.of(context).colorScheme.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyBarChart extends StatelessWidget {
  const _DailyBarChart({required this.data, required this.color});

  final List<DailyProgress> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        maxY:
            data.fold<int>(
              1,
              (max, item) => item.completed > max ? item.completed : max,
            ) +
            1,
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    HabitCatalog.weekdayLabel(data[index].date.weekday),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(
          data.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: <BarChartRodData>[
              BarChartRodData(
                toY: data[index].completed.toDouble(),
                color: color,
                width: 14,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.insight, required this.positive});

  final HabitInsight insight;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = positive
        ? HabitCatalog.category(insight.habit.category).color
        : Colors.orange;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              HabitCatalog.icon(insight.habit.icon),
              color: color,
              size: 20,
            ),
          ),
          title: Text(insight.habit.title),
          subtitle: Text(
            positive
                ? '${insight.currentStreak} day streak  •  ${(insight.completionRate * 100).round()}% done'
                : '${insight.missedDays} missed day${insight.missedDays == 1 ? '' : 's'}  •  restart today',
          ),
          trailing: Text(
            '${(insight.completionRate * 100).round()}%',
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
