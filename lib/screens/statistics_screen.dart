import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common.dart';

enum _Period { month, sixMonths, all }

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  _Period _period = _Period.month;
  int _touchedIndex = -1;

  List<Expense> _filter(List<Expense> all) {
    final now = DateTime.now();
    switch (_period) {
      case _Period.month:
        return all.where((e) => e.date.year == now.year && e.date.month == now.month).toList();
      case _Period.sixMonths:
        final start = DateTime(now.year, now.month - 5, 1);
        return all.where((e) => !e.date.isBefore(start)).toList();
      case _Period.all:
        return all;
    }
  }

  String _averageLabel(List<Expense> list, double total, NumberFormat f) {
    final now = DateTime.now();
    switch (_period) {
      case _Period.month:
        return '${f.format(total / now.day)} / jour';
      case _Period.sixMonths:
        return '${f.format(total / 6)} / mois';
      case _Period.all:
        if (list.isEmpty) return '—';
        final first = list.map((e) => e.date).reduce((a, b) => a.isBefore(b) ? a : b);
        final months = (now.year - first.year) * 12 + now.month - first.month + 1;
        return '${f.format(total / months)} / mois';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final formatter = moneyFormat(context);
    final provider = context.watch<ExpenseProvider>();
    final all = provider.allExpensesUnfiltered;

    if (all.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Analyses')),
        body: const Center(
          child: EmptyState(
            icon: Icons.insights_rounded,
            title: 'Pas encore de données',
            message: 'Vos analyses apparaîtront dès votre première dépense.',
          ),
        ),
      );
    }

    final list = _filter(all);
    final total = list.fold(0.0, (s, e) => s + e.amount);
    final totals = <String, double>{};
    for (final e in list) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final entries = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final touched = _touchedIndex >= 0 && _touchedIndex < entries.length ? entries[_touchedIndex] : null;
    final periodLabel = switch (_period) {
      _Period.month => 'Ce mois-ci',
      _Period.sixMonths => '6 derniers mois',
      _Period.all => 'Depuis le début',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Analyses')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          SegmentedButton<_Period>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: _Period.month, label: Text('Mois')),
              ButtonSegment(value: _Period.sixMonths, label: Text('6 mois')),
              ButtonSegment(value: _Period.all, label: Text('Tout')),
            ],
            selected: {_period},
            onSelectionChanged: (s) => setState(() {
              _period = s.first;
              _touchedIndex = -1;
            }),
          ),
          const SizedBox(height: 16),

          // ---- Synthèse ----
          HeroCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(periodLabel, style: const TextStyle(color: AppColors.nightMuted, fontSize: 14)),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatter.format(total),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1, fontFeatures: AppColors.tabular),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _HeroMetric(icon: Icons.receipt_long_outlined, label: '${list.length} dépense${list.length > 1 ? 's' : ''}'),
                    const SizedBox(width: 10),
                    _HeroMetric(icon: Icons.speed_rounded, label: _averageLabel(list, total, formatter)),
                  ],
                ),
              ],
            ),
          ),

          // ---- Répartition ----
          const SectionHeader('Répartition', padding: EdgeInsets.fromLTRB(4, 24, 4, 12)),
          if (entries.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Aucune dépense sur cette période')),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 72,
                          startDegreeOffset: -90,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                if (!event.isInterestedForInteractions || response?.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = response!.touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: List.generate(entries.length, (i) {
                            final isTouched = i == _touchedIndex;
                            return PieChartSectionData(
                              color: AppCategories.getColor(entries[i].key),
                              value: entries[i].value,
                              showTitle: false,
                              radius: isTouched ? 30 : 22,
                            );
                          }),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (touched != null)
                            Text(AppCategories.getIcon(touched.key), style: const TextStyle(fontSize: 22)),
                          Text(
                            touched?.key ?? '${entries.length} catégorie${entries.length > 1 ? 's' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            touched == null
                                ? formatter.format(total)
                                : '${(touched.value / total * 100).toStringAsFixed(0)} %',
                            style: theme.textTheme.titleLarge?.copyWith(fontFeatures: AppColors.tabular),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ---- Évolution ----
          const SectionHeader('Évolution sur 6 mois', padding: EdgeInsets.fromLTRB(4, 24, 4, 12)),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 20, 12),
              child: SizedBox(height: 200, child: _TrendChart(expenses: all, formatter: formatter)),
            ),
          ),

          // ---- Classement ----
          if (entries.isNotEmpty) ...[
            const SectionHeader('Classement', padding: EdgeInsets.fromLTRB(4, 24, 4, 12)),
            GroupedCard(
              children: [
                for (var i = 0; i < entries.length; i++)
                  _RankRow(
                    rank: i + 1,
                    category: entries[i].key,
                    amount: formatter.format(entries[i].value),
                    share: total == 0 ? 0 : entries[i].value / total,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroMetric({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: AppColors.emeraldLight),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: AppColors.tabular),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  final List<Expense> expenses;
  final NumberFormat formatter;

  const _TrendChart({required this.expenses, required this.formatter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i, 1));
    final values = List<double>.filled(6, 0);
    for (final e in expenses) {
      for (var i = 0; i < 6; i++) {
        if (e.date.year == months[i].year && e.date.month == months[i].month) values[i] += e.amount;
      }
    }
    final maxY = values.fold<double>(0, (m, v) => v > m ? v : m);
    final top = maxY == 0 ? 1.0 : maxY * 1.25;
    final compact = NumberFormat.compact(locale: 'fr_FR');
    final line = scheme.primary;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: top,
        minX: 0,
        maxX: 5,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: top / 4,
          getDrawingHorizontalLine: (_) => FlLine(color: scheme.outlineVariant, strokeWidth: 1, dashArray: [4, 4]),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: top / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value >= top) return const SizedBox();
                return Text(compact.format(value), style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i > 5 || value != i.toDouble()) return const SizedBox();
                final isCurrent = i == 5;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('MMM', 'fr_FR').format(months[i]).replaceAll('.', ''),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: isCurrent ? scheme.onSurface : scheme.onSurfaceVariant,
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => scheme.inverseSurface,
            getTooltipItems: (spots) => spots
                .map((s) => LineTooltipItem(
                      formatter.format(s.y),
                      TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w700),
                    ))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (var i = 0; i < 6; i++) FlSpot(i.toDouble(), values[i])],
            isCurved: true,
            preventCurveOverShooting: true,
            curveSmoothness: 0.3,
            color: line,
            barWidth: 3.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
                radius: index == 5 ? 6 : 4,
                color: index == 5 ? line : scheme.surface,
                strokeWidth: 3,
                strokeColor: line,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [line.withValues(alpha: 0.30), line.withValues(alpha: 0.0)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  final int rank;
  final String category;
  final String amount;
  final double share;

  const _RankRow({required this.rank, required this.category, required this.amount, required this.share});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppCategories.getColor(category);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          CategoryAvatar(category: category, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('#$rank ', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    Expanded(child: Text(category, style: theme.textTheme.titleSmall)),
                    Text(amount, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, fontFeatures: AppColors.tabular)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: share,
                          minHeight: 6,
                          color: color,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 40,
                      child: Text(
                        '${(share * 100).toStringAsFixed(0)} %',
                        textAlign: TextAlign.right,
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
