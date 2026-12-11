import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/recurring_provider.dart';
import '../widgets/expense_card.dart';
import '../widgets/category_chip.dart';
import '../widgets/summary_card.dart';
import '../widgets/export_dialog.dart';
import '../utils/constants.dart';
import 'add_expense_screen.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';
import 'recurring_screen.dart';

/// Écran principal : barre de navigation inférieure entre les 4 sections.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          _ExpensesTab(),
          StatisticsScreen(),
          RecurringScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Dépenses',
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Statistiques',
            ),
            NavigationDestination(
              icon: Icon(Icons.repeat),
              selectedIcon: Icon(Icons.repeat_on),
              label: 'Récurrentes',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Réglages',
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpensesTab extends StatelessWidget {
  const _ExpensesTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final currency = context.watch<SettingsProvider>().currency;
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: currency, decimalDigits: 0);
    final groups = _groupByDay(provider.expenses);
    final hasAnyExpense = provider.allExpensesUnfiltered.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes dépenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Exporter en PDF',
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => ExportDialog(
                  allExpenses: provider.allExpensesUnfiltered,
                  currency: currency,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            sliver: SliverToBoxAdapter(child: SummaryCard()),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: TextField(
                onChanged: provider.setSearchQuery,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Rechercher une dépense',
                  prefixIcon: Icon(Icons.search),
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                children: [
                  CategoryChip(
                    label: 'Toutes',
                    selected: provider.selectedCategory == null,
                    onTap: () => provider.setCategory(null),
                  ),
                  ...AppCategories.categories.map((cat) => CategoryChip(
                        label: cat['name']!,
                        icon: cat['icon'],
                        selected: provider.selectedCategory == cat['name'],
                        onTap: () => provider.setCategory(cat['name']),
                      )),
                ],
              ),
            ),
          ),
          if (groups.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(filtered: hasAnyExpense),
            )
          else
            for (final group in groups) ...[
              SliverToBoxAdapter(
                child: _DayHeader(
                  label: _dayLabel(group.day),
                  total: formatter.format(group.total),
                ),
              ),
              SliverList.builder(
                itemCount: group.expenses.length,
                itemBuilder: (context, i) {
                  final expense = group.expenses[i];
                  return ExpenseCard(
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
                  );
                },
              ),
            ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
      ),
    );
  }

  static List<_DayGroup> _groupByDay(List<Expense> expenses) {
    final sorted = [...expenses]..sort((a, b) => b.date.compareTo(a.date));
    final groups = <_DayGroup>[];
    for (final e in sorted) {
      final day = DateTime(e.date.year, e.date.month, e.date.day);
      if (groups.isEmpty || groups.last.day != day) {
        groups.add(_DayGroup(day));
      }
      groups.last.expenses.add(e);
    }
    return groups;
  }

  static String _dayLabel(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return "Aujourd'hui";
    if (diff == 1) return 'Hier';
    final pattern = day.year == now.year ? 'EEEE d MMMM' : 'EEEE d MMMM yyyy';
    final label = DateFormat(pattern, 'fr_FR').format(day);
    return label[0].toUpperCase() + label.substring(1);
  }
}

class _DayGroup {
  final DateTime day;
  final List<Expense> expenses = [];

  _DayGroup(this.day);

  double get total => expenses.fold(0.0, (sum, e) => sum + e.amount);
}

class _DayHeader extends StatelessWidget {
  final String label;
  final String total;

  const _DayHeader({required this.label, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(total, style: style),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool filtered;

  const _EmptyState({required this.filtered});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              filtered ? Icons.search_off : Icons.receipt_long,
              size: 40,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            filtered ? 'Aucun résultat' : 'Aucune dépense pour le moment',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            filtered
                ? 'Essayez une autre recherche ou catégorie.'
                : 'Appuyez sur « Ajouter » pour enregistrer votre première dépense.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
