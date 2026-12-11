import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recurring_expense.dart';
import '../providers/recurring_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common.dart';

/// Charges fixes : dépenses ajoutées automatiquement chaque mois.
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatter = moneyFormat(context);
    final items = context.watch<RecurringProvider>().recurringExpenses;
    final monthlyTotal = items.fold<double>(0, (sum, r) => sum + r.amount);
    final next = _nextDue(items);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Charges fixes'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filledTonal(
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Nouvelle charge fixe',
              onPressed: () => _showAddSheet(context),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: EmptyState(
                icon: Icons.event_repeat_rounded,
                title: 'Aucune charge fixe',
                message: 'Loyer, abonnements, forfait… Ajoutez-les une fois, '
                    'elles seront enregistrées automatiquement chaque mois.',
                action: FilledButton.icon(
                  onPressed: () => _showAddSheet(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Ajouter une charge fixe'),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total prélevé chaque mois', style: TextStyle(color: AppColors.nightMuted, fontSize: 14)),
                      const SizedBox(height: 6),
                      Text(
                        formatter.format(monthlyTotal),
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1, fontFeatures: AppColors.tabular),
                      ),
                      if (next != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.schedule_rounded, size: 16, color: AppColors.emeraldLight),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Prochaine : ${next.description} · le ${next.dayOfMonth}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SectionHeader(
                  '${items.length} charge${items.length > 1 ? 's' : ''} fixe${items.length > 1 ? 's' : ''}',
                  padding: const EdgeInsets.fromLTRB(4, 24, 4, 12),
                ),
                GroupedCard(
                  children: [
                    for (final r in items)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                        child: Row(
                          children: [
                            CategoryAvatar(category: r.category),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(r.description, style: theme.textTheme.titleSmall?.copyWith(fontSize: 15)),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Chaque mois · le ${r.dayOfMonth}',
                                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatter.format(r.amount),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                fontFeatures: AppColors.tabular,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.more_vert_rounded),
                              color: theme.colorScheme.onSurfaceVariant,
                              tooltip: 'Supprimer ${r.description}',
                              onPressed: () => _confirmDelete(context, r),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }

  /// Prochaine charge à venir (à partir d'aujourd'hui, sinon le mois suivant).
  static RecurringExpense? _nextDue(List<RecurringExpense> items) {
    if (items.isEmpty) return null;
    final today = DateTime.now().day;
    final sorted = [...items]..sort((a, b) => a.dayOfMonth.compareTo(b.dayOfMonth));
    return sorted.firstWhere((r) => r.dayOfMonth >= today, orElse: () => sorted.first);
  }

  Future<void> _confirmDelete(BuildContext context, RecurringExpense r) async {
    final provider = context.read<RecurringProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette charge fixe ?'),
        content: Text('« ${r.description} » ne sera plus ajoutée automatiquement. '
            'Les dépenses déjà enregistrées sont conservées.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) await provider.deleteRecurring(r.id!);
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

  double? _parseAmount(String value) => double.tryParse(value.replaceAll(' ', '').replaceAll(',', '.'));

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
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Nouvelle charge fixe', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Elle sera ajoutée à vos dépenses le jour choisi, chaque mois.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nom', hintText: 'Ex : Loyer'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Le nom est requis' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Montant', suffixText: currency),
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
