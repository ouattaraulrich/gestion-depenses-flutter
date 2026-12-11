import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/recurring_expense.dart';
import '../providers/recurring_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/expense_card.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = context.watch<SettingsProvider>().currency;
    final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: currency, decimalDigits: 0);
    final provider = context.watch<RecurringProvider>();
    final items = provider.recurringExpenses;
    final monthlyTotal = items.fold<double>(0, (sum, r) => sum + r.amount);

    return Scaffold(
      appBar: AppBar(title: const Text('Dépenses récurrentes')),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
                      child: Icon(Icons.repeat, size: 40, color: scheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 16),
                    Text('Aucune dépense récurrente', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Loyer, abonnement Internet… elles seront ajoutées automatiquement chaque mois.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(Icons.event_repeat, color: scheme.onPrimaryContainer),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Total mensuel fixe',
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
                          ),
                        ),
                        Text(
                          formatter.format(monthlyTotal),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final r in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                        child: Row(
                          children: [
                            CategoryAvatar(category: r.category),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.description, style: theme.textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Le ${r.dayOfMonth} de chaque mois',
                                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatter.format(r.amount),
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              color: scheme.onSurfaceVariant,
                              tooltip: 'Supprimer',
                              onPressed: () => _confirmDelete(context, r),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => _showAddSheet(context),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, RecurringExpense r) async {
    final provider = context.read<RecurringProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la récurrence ?'),
        content: Text('« ${r.description} » ne sera plus ajoutée automatiquement. '
            'Les dépenses déjà générées sont conservées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await provider.deleteRecurring(r.id!);
    }
  }

  void _showAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddRecurringSheet(),
    );
  }
}

class _AddRecurringSheet extends StatefulWidget {
  const _AddRecurringSheet();

  @override
  State<_AddRecurringSheet> createState() => _AddRecurringSheetState();
}

class _AddRecurringSheetState extends State<_AddRecurringSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = AppCategories.categories.first['name']!;
  int _day = 1;

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  double? _parseAmount(String value) =>
      double.tryParse(value.replaceAll(' ', '').replaceAll(',', '.'));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final startMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    await context.read<RecurringProvider>().addRecurring(
          RecurringExpense(
            description: _descController.text.trim(),
            amount: _parseAmount(_amountController.text)!,
            category: _category,
            dayOfMonth: _day,
            startMonth: startMonth,
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<SettingsProvider>().currency;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nouvelle dépense récurrente', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Ex : Loyer',
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'La description est requise' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Montant',
                  suffixText: currency,
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                validator: (v) {
                  final parsed = _parseAmount(v ?? '');
                  return parsed == null || parsed <= 0 ? 'Montant invalide' : null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Catégorie'),
                      items: AppCategories.categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat['name'],
                          child: Text('${cat['icon']}  ${cat['name']}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      initialValue: _day,
                      decoration: const InputDecoration(labelText: 'Jour'),
                      items: List.generate(28, (i) => i + 1)
                          .map((d) => DropdownMenuItem(value: d, child: Text('Le $d')))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _day = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: const Text('Ajouter')),
            ],
          ),
        ),
      ),
    );
  }
}
