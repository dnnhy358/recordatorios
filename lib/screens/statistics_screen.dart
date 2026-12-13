import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/utils.dart';
import '../data/models/enums.dart';
import '../providers/reminder_provider.dart';
import '../providers/settings_provider.dart';

/// Estadisticas de productividad con grafico de los ultimos 7 dias.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReminderProvider>();
    final en = context.watch<SettingsProvider>().settings.language == AppLanguage.en;
    final stats = provider.stats;

    final weekdays = <String, int>{};
    for (final e in stats.completedLast7Days.entries) {
      weekdays[DateFormat.E(en ? 'en' : 'es')
          .format(_dateForWeekday(e.key))] = e.value;
    }
    final entries = weekdays.entries.toList();
    final maxY = (entries.map((e) => e.value).fold<int>(0, (a, b) => a > b ? a : b) + 1)
        .toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Text(context.tr('productive_stats'),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.9,
          children: [
            _statCard(context, context.tr('completed_today'),
                '${stats.todayCompleted}', Icons.check_circle_rounded,
                const Color(0xFF34C759)),
            _statCard(context, context.tr('pending_tasks'), '${stats.pending}',
                Icons.pending_actions_rounded, const Color(0xFF007AFF)),
            _statCard(context, context.tr('overdue'), '${stats.overdue}',
                Icons.warning_amber_rounded, const Color(0xFFFF3B30)),
            _statCard(context, context.tr('streak'), '${stats.currentStreak}',
                Icons.local_fire_department_rounded, const Color(0xFFFF9500)),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('last_7_days'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= entries.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(entries[i].key,
                                    style: const TextStyle(fontSize: 11)),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < entries.length; i++)
                          BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                              toY: entries[i].value.toDouble(),
                              color: Theme.of(context).colorScheme.primary,
                              width: 18,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('by_priority'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final p in Priority.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(Utils.priorityIcon(p),
                            color: Utils.priorityColor(p), size: 18),
                        const SizedBox(width: 8),
                        Text(Utils.priorityLabel(p, en: en)),
                        const Spacer(),
                        Text('${stats.byPriority[p] ?? 0}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                const Divider(),
                Row(
                  children: [
                    Text(context.tr('completion_rate')),
                    const Spacer(),
                    Text('${(stats.completionRate * 100).round()}%',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  DateTime _dateForWeekday(int weekday) {
    final now = DateTime.now();
    return now.subtract(Duration(days: (now.weekday - weekday) % 7));
  }

  Widget _statCard(BuildContext context, String label, String value,
      IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 22),
            Text(value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800, color: color)),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
