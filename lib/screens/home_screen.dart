import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/recurring_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/common.dart';
import '../widgets/expense_card.dart';
import '../widgets/export_dialog.dart';
import 'add_expense_screen.dart';
import 'recurring_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

/// Écran principal : 4 onglets et un bouton central « + » pour ajouter une dépense.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkRecurring());
  }

  Future<void> _checkRecurring() async {
    final expenseProvider = context.read<ExpenseProvider>();
    final recurringProvider = context.read<RecurringProvider>();
    final count = await recurringProvider.generateDueExpenses(expenseProvider);

    if (count > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count dépense(s) récurrente(s) ajoutée(s) automatiquement')),
      );
    }
  }

  void _openAdd() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddExpenseScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          _OverviewTab(),
          StatisticsScreen(),
          RecurringScreen(),
          SettingsScreen(),
        ],
      ),
      floatingActionButton: Semantics(
        label: 'Ajouter une dépense',
        button: true,
        child: SizedBox(
          width: 64,
          height: 64,
          child: FloatingActionButton(
            onPressed: _openAdd,
            tooltip: 'Ajouter une dépense',
            child: const Icon(Icons.add_rounded, size: 34),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: AppColors.night.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, -4)),
          ],
        ),
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          child: Row(
            children: [
              _NavItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Accueil', index: 0, current: _index, onTap: _select),
              _NavItem(icon: Icons.insights_outlined, selectedIcon: Icons.insights, label: 'Analyses', index: 1, current: _index, onTap: _select),
              const SizedBox(width: 72),
              _NavItem(icon: Icons.event_repeat_outlined, selectedIcon: Icons.event_repeat, label: 'Fixes', index: 2, current: _index, onTap: _select),
              _NavItem(icon: Icons.tune_outlined, selectedIcon: Icons.tune, label: 'Réglages', index: 3, current: _index, onTap: _select),
            ],
          ),
        ),
      ),
      backgroundColor: scheme.surface,
    );
  }

  void _select(int i) => setState(() => _index = i);
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int index;
  final int current;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.index,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = index == current;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkResponse(
          onTap: () => onTap(index),
          radius: 36,
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: selected ? scheme.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(selected ? selectedIcon : icon, color: color, size: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Onglet Accueil
// ---------------------------------------------------------------------------

class _OverviewTab extends StatefulWidget {
  const _OverviewTab();

  @override
  State<_OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<_OverviewTab> {
  bool _searching = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch(ExpenseProvider provider) {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _searchController.clear();
      provider.setSearchQuery('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final formatter = moneyFormat(context);
    final theme = Theme.of(context);
    final groups = _groupByDay(provider.expenses);
    final hasAnyExpense = provider.allExpensesUnfiltered.isNotEmpty;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _OverviewHeader(
                searching: _searching,
                searchController: _searchController,
                onToggleSearch: () => _toggleSearch(provider),
              ),
            ),
            if (hasAnyExpense) ...[
              const SliverToBoxAdapter(child: SectionHeader('Ce mois par catégorie')),
              const SliverToBoxAdapter(child: _CategoryStrip()),
            ],
            SliverToBoxAdapter(
              child: SectionHeader(
                'Transactions',
                trailing: provider.selectedCategory == null
                    ? null
                    : InputChip(
                        label: Text(provider.selectedCategory!),
                        avatar: Text(AppCategories.getIcon(provider.selectedCategory!)),
                        onDeleted: () => provider.setCategory(null),
                        onPressed: () => provider.setCategory(null),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        labelStyle: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                        deleteIconColor: theme.colorScheme.onPrimaryContainer,
                      ),
              ),
            ),
            if (groups.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: hasAnyExpense ? Icons.search_off_rounded : Icons.receipt_long_rounded,
                  title: hasAnyExpense ? 'Aucun résultat' : 'Aucune dépense pour le moment',
                  message: hasAnyExpense
                      ? 'Essayez une autre recherche ou retirez le filtre de catégorie.'
                      : 'Touchez le bouton + en bas de l\'écran pour enregistrer votre première dépense.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: groups.length,
                  itemBuilder: (context, i) {
                    final group = groups[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _dayLabel(group.day),
                                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                  ),
                                ),
                                Text(
                                  formatter.format(group.total),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontFeatures: AppColors.tabular,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GroupedCard(
                            children: [
                              for (final expense in group.expenses)
                                ExpenseCard(
                                  expense: expense,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
                                  ),
                                  onDelete: () async {
                                    final messenger = ScaffoldMessenger.of(context);
                                    try {
                                      await provider.deleteExpense(expense.id!);
                                    } catch (_) {
                                      messenger.showSnackBar(
                                        const SnackBar(content: Text('La suppression a échoué')),
                                      );
                                    }
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  static List<_DayGroup> _groupByDay(List<Expense> expenses) {
    final sorted = [...expenses]..sort((a, b) => b.date.compareTo(a.date));
    final groups = <_DayGroup>[];
    for (final e in sorted) {
      final day = DateTime(e.date.year, e.date.month, e.date.day);
      if (groups.isEmpty || groups.last.day != day) groups.add(_DayGroup(day));
      groups.last.expenses.add(e);
    }
    return groups;
  }

  static String _dayLabel(DateTime day) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day).difference(day).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    final pattern = day.year == now.year ? 'EEEE d MMMM' : 'EEEE d MMMM yyyy';
    return capitalize(DateFormat(pattern, 'fr_FR').format(day));
  }
}

class _DayGroup {
  final DateTime day;
  final List<Expense> expenses = [];

  _DayGroup(this.day);

  double get total => expenses.fold(0.0, (sum, e) => sum + e.amount);
}

/// En-tête bleu nuit : salutation, recherche, dépensé du mois, jauge de budget.
class _OverviewHeader extends StatelessWidget {
  final bool searching;
  final TextEditingController searchController;
  final VoidCallback onToggleSearch;

  const _OverviewHeader({
    required this.searching,
    required this.searchController,
    required this.onToggleSearch,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final currency = context.watch<SettingsProvider>().currency;
    final formatter = moneyFormat(context);
    final now = DateTime.now();
    final monthName = DateFormat('MMMM', 'fr_FR').format(now);
    final budget = provider.globalBudget;
    final spent = provider.totalThisMonth;
    final today = provider.allExpensesUnfiltered
        .where((e) => e.date.year == now.year && e.date.month == now.month && e.date.day == now.day)
        .fold(0.0, (s, e) => s + e.amount);
    final remaining = budget == null ? null : budget - spent;

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ligne du haut : salutation ou champ de recherche
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: searching
                  ? Row(
                      key: const ValueKey('search'),
                      children: [
                        Expanded(
                          child: TextField(
                            controller: searchController,
                            autofocus: true,
                            onChanged: provider.setSearchQuery,
                            style: const TextStyle(color: Colors.white),
                            cursorColor: AppColors.emeraldLight,
                            decoration: InputDecoration(
                              hintText: 'Rechercher une dépense',
                              hintStyle: const TextStyle(color: AppColors.nightMuted),
                              prefixIcon: const Icon(Icons.search, color: AppColors.nightMuted),
                              filled: true,
                              fillColor: Colors.white.withValues(alpha: 0.08),
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: AppColors.emeraldLight),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _HeaderIconButton(icon: Icons.close, tooltip: 'Fermer la recherche', onTap: onToggleSearch),
                      ],
                    )
                  : Row(
                      key: const ValueKey('title'),
                      children: [
                        const AppLogo(size: 44),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _greeting(now),
                                style: const TextStyle(color: AppColors.nightMuted, fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              const Text(
                                appName,
                                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                              ),
                            ],
                          ),
                        ),
                        _HeaderIconButton(icon: Icons.search, tooltip: 'Rechercher', onTap: onToggleSearch),
                        const SizedBox(width: 8),
                        _HeaderIconButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: 'Exporter en PDF',
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => ExportDialog(
                              allExpenses: provider.allExpensesUnfiltered,
                              currency: currency,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),

          // Montant du mois + jauge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dépensé en $monthName',
                      style: const TextStyle(color: AppColors.nightMuted, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: spent),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatter.format(value),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            fontFeatures: AppColors.tabular,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total depuis le début : ${formatter.format(provider.total)}',
                      style: const TextStyle(color: AppColors.nightMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              _BudgetRing(
                spent: spent,
                budget: budget,
                onTap: () => showBudgetDialog(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Trois indicateurs
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  _HeaderStat(label: "Aujourd'hui", value: formatter.format(today)),
                  const _StatDivider(),
                  _HeaderStat(label: 'Budget', value: budget == null ? '—' : formatter.format(budget)),
                  const _StatDivider(),
                  _HeaderStat(
                    label: remaining != null && remaining < 0 ? 'Dépassement' : 'Reste',
                    value: remaining == null ? '—' : formatter.format(remaining.abs()),
                    color: remaining != null && remaining < 0 ? AppColors.coral : AppColors.emeraldLight,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _greeting(DateTime now) {
    if (now.hour < 12) return 'Bonjour ☀️';
    if (now.hour < 18) return 'Bon après-midi 👋';
    return 'Bonsoir 🌙';
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, color: Colors.white, size: 22)),
        ),
      ),
    );
  }
}

class _BudgetRing extends StatelessWidget {
  final double spent;
  final double? budget;
  final VoidCallback onTap;

  const _BudgetRing({required this.spent, required this.budget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const size = 96.0;

    if (budget == null || budget == 0) {
      return Semantics(
        button: true,
        label: 'Définir un budget',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.emeraldLight.withValues(alpha: 0.6), width: 2),
              color: AppColors.emerald.withValues(alpha: 0.10),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_rounded, color: AppColors.emeraldLight),
                Text('Budget', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
    }

    final ratio = spent / budget!;
    final color = ratio >= 1
        ? AppColors.coral
        : ratio >= 0.8
            ? AppColors.amber
            : AppColors.emeraldLight;

    return Semantics(
      button: true,
      label: '${(ratio * 100).round()} % du budget utilisé. Modifier le budget',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: ratio.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: value,
                  strokeWidth: 9,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: Colors.white.withValues(alpha: 0.10),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(ratio * 100).round()} %',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                      ),
                      const Text('du budget', style: TextStyle(color: AppColors.nightMuted, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _HeaderStat({required this.label, required this.value, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: AppColors.nightMuted, fontSize: 12)),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800, fontFeatures: AppColors.tabular),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, color: Colors.white.withValues(alpha: 0.10));
  }
}

/// Bandeau horizontal des catégories du mois ; toucher une tuile filtre la liste.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final formatter = moneyFormat(context);
    final theme = Theme.of(context);
    final totals = provider.totalsByCategoryThisMonth;
    final monthTotal = totals.values.fold(0.0, (a, b) => a + b);
    final names = AppCategories.categories.map((c) => c['name']!).toList()
      ..sort((a, b) => (totals[b] ?? 0).compareTo(totals[a] ?? 0));

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: names.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final name = names[i];
          final amount = totals[name] ?? 0;
          final share = monthTotal == 0 ? 0.0 : amount / monthTotal;
          final selected = provider.selectedCategory == name;
          final color = AppCategories.getColor(name);
          final muted = amount == 0;

          return Semantics(
            button: true,
            selected: selected,
            label: '$name, ${formatter.format(amount)} ce mois',
            child: GestureDetector(
              onTap: () => provider.setCategory(selected ? null : name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 124,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected ? color.withValues(alpha: 0.12) : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  border: Border.all(color: selected ? color : Colors.transparent, width: 2),
                ),
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: muted && !selected ? 0.55 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CategoryAvatar(category: name, size: 36),
                        const Spacer(),
                        Text(name, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatter.format(amount),
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, fontFeatures: AppColors.tabular),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: share,
                            minHeight: 4,
                            color: color,
                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
