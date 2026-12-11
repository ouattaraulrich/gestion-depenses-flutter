import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../widgets/expense_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = context.watch<SettingsProvider>().currency;
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: currency, decimalDigits: 0);
    final compact = NumberFormat.compact(locale: 'fr_FR');
    final provider = context.watch<ExpenseProvider>();
    final totals = provider.totalsByCategory;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: totals.isEmpty
          ? const _NoData()
          : Builder(builder: (context) {
              final entries = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
              final monthly = _monthlyTotals(provider);
              final maxMonthly = monthly.fold<double>(0, (m, e) => e.value > m ? e.value : m);
              final average = monthly.fold<double>(0, (s, e) => s + e.value) / monthly.length;
              final touched = _touchedIndex >= 0 && _touchedIndex < entries.length ? entries[_touchedIndex] : null;

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  // ---- Chiffres clés ----
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          label: 'Ce mois-ci',
                          value: formatter.format(provider.totalThisMonth),
                          icon: Icons.calendar_month_outlined,
                          highlight: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          label: 'Moyenne (6 mois)',
                          value: formatter.format(average),
                          icon: Icons.trending_flat,
                        ),
                      ),
                    ],
                  ),

                  const _SectionTitle('Répartition par catégorie'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 210,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                PieChart(
                                  PieChartData(
                                    sectionsSpace: 3,
                                    centerSpaceRadius: 62,
                                    pieTouchData: PieTouchData(
                                      touchCallback: (event, response) {
                                        setState(() {
                                          if (!event.isInterestedForInteractions ||
                                              response?.touchedSection == null) {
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
                                        radius: isTouched ? 34 : 26,
                                      );
                                    }),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      touched?.key ?? 'Total',
                                      style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatter.format(touched?.value ?? provider.total),
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: entries.map((e) {
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: AppCategories.getColor(e.key),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(e.key, style: theme.textTheme.bodySmall),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const _SectionTitle('6 derniers mois'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 8),
                      child: SizedBox(
                        height: 200,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: maxMonthly == 0 ? 1 : maxMonthly * 1.2,
                            barTouchData: BarTouchData(
                              touchTooltipData: BarTouchTooltipData(
                                getTooltipColor: (_) => scheme.inverseSurface,
                                getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
                                  formatter.format(rod.toY),
                                  TextStyle(color: scheme.onInverseSurface, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 22,
                                  getTitlesWidget: (value, meta) {
                                    final i = value.toInt();
                                    if (i < 0 || i >= monthly.length || monthly[i].value == 0) {
                                      return const SizedBox();
                                    }
                                    return Text(
                                      compact.format(monthly[i].value),
                                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                                    );
                                  },
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 28,
                                  getTitlesWidget: (value, meta) {
                                    final i = value.toInt();
                                    if (i < 0 || i >= monthly.length) return const SizedBox();
                                    final isCurrent = i == monthly.length - 1;
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        monthly[i].key,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: isCurrent ? scheme.onSurface : scheme.onSurfaceVariant,
                                          fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: List.generate(monthly.length, (i) {
                              final isCurrent = i == monthly.length - 1;
                              return BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: monthly[i].value,
                                    color: isCurrent ? scheme.primary : scheme.primary.withValues(alpha: 0.35),
                                    width: 24,
                                    borderRadius: BorderRadius.circular(8),
                                    backDrawRodData: BackgroundBarChartRodData(
                                      show: true,
                                      toY: maxMonthly == 0 ? 1 : maxMonthly * 1.2,
                                      color: scheme.surfaceContainerHighest,
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const _SectionTitle('Détail par catégorie'),
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < entries.length; i++) ...[
                          if (i > 0) const Divider(indent: 68),
                          _CategoryRow(
                            category: entries[i].key,
                            amount: formatter.format(entries[i].value),
                            share: provider.total == 0 ? 0 : entries[i].value / provider.total,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            }),
    );
  }

  List<MapEntry<String, double>> _monthlyTotals(ExpenseProvider provider) {
    final now = DateTime.now();
    final months = List.generate(6, (i) => DateTime(now.year, now.month - 5 + i, 1));
    final values = List<double>.filled(6, 0);

    for (final e in provider.allExpensesUnfiltered) {
      for (var i = 0; i < months.length; i++) {
        if (e.date.year == months[i].year && e.date.month == months[i].month) {
          values[i] += e.amount;
        }
      }
    }

    return List.generate(6, (i) {
      final label = DateFormat('MMM', 'fr_FR').format(months[i]).replaceAll('.', '');
      return MapEntry(label, values[i]);
    });
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: highlight ? scheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: highlight ? scheme.onPrimaryContainer : scheme.onSurfaceVariant),
            const SizedBox(height: 10),
            Text(label, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String category;
  final String amount;
  final double share;

  const _CategoryRow({required this.category, required this.amount, required this.share});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppCategories.getColor(category);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                    Expanded(child: Text(category, style: theme.textTheme.titleSmall)),
                    Text(amount, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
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
                      width: 38,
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

class _NoData extends StatelessWidget {
  const _NoData();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, shape: BoxShape.circle),
              child: Icon(Icons.pie_chart_outline, size: 40, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Text('Pas encore de données', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Vos statistiques apparaîtront après votre première dépense.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
