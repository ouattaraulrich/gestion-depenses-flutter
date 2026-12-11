import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// Saisie ou modification d'une dépense avec pavé numérique intégré.
class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _descriptionController = TextEditingController();

  /// Montant saisi au pavé, sous forme de texte (« 12500 », « 12,5 »).
  String _amount = '';
  String _category = AppCategories.categories.first['name']!;
  DateTime _date = DateTime.now();
  bool _saving = false;
  bool _showAmountError = false;

  bool get isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    if (e != null) {
      _descriptionController.text = e.description;
      _amount = e.amount == e.amount.roundToDouble()
          ? e.amount.toStringAsFixed(0)
          : e.amount.toString().replaceAll('.', ',');
      _category = e.category;
      _date = e.date;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  double? get _parsedAmount => double.tryParse(_amount.replaceAll(',', '.'));

  void _onKey(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      _showAmountError = false;
      if (key == '⌫') {
        if (_amount.isNotEmpty) _amount = _amount.substring(0, _amount.length - 1);
        return;
      }
      if (key == ',') {
        if (!_amount.contains(',')) _amount = _amount.isEmpty ? '0,' : '$_amount,';
        return;
      }
      final parts = _amount.split(',');
      if (parts.length == 2 && parts[1].length >= 2) return; // 2 décimales max
      if (parts.length == 1 && parts[0].length >= 10) return; // garde-fou
      if (_amount == '0') {
        _amount = key;
      } else {
        _amount += key;
      }
    });
  }

  String _displayAmount() {
    if (_amount.isEmpty) return '0';
    final parts = _amount.split(',');
    final intPart = int.tryParse(parts[0]) ?? 0;
    final grouped = NumberFormat('#,##0', 'fr_FR').format(intPart);
    return parts.length == 2 ? '$grouped,${parts[1]}' : grouped;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amount = _parsedAmount;
    if (amount == null || amount <= 0) {
      HapticFeedback.heavyImpact();
      setState(() => _showAmountError = true);
      return;
    }
    setState(() => _saving = true);

    final provider = context.read<ExpenseProvider>();
    final description = _descriptionController.text.trim();
    final expense = Expense(
      id: widget.expense?.id,
      description: description.isEmpty ? _category : description,
      amount: amount,
      category: _category,
      date: _date,
    );

    try {
      if (isEditing) {
        await provider.updateExpense(expense);
      } else {
        await provider.addExpense(expense);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("L'enregistrement a échoué")),
      );
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la dépense ?'),
        content: const Text('Cette action est définitive.'),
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

    if (confirm == true && mounted) {
      await context.read<ExpenseProvider>().deleteExpense(widget.expense!.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = context.watch<SettingsProvider>().currency;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final isToday = _isSameDay(_date, today);
    final isYesterday = _isSameDay(_date, yesterday);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Column(
          children: [
            // ---- En-tête : montant ----
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              padding: EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 4, 8, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        tooltip: 'Fermer',
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          isEditing ? 'Modifier la dépense' : 'Nouvelle dépense',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (isEditing)
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                          tooltip: 'Supprimer',
                          onPressed: _delete,
                        )
                      else
                        const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    label: 'Montant ${_displayAmount()} $currency',
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _displayAmount(),
                              style: TextStyle(
                                color: _amount.isEmpty ? Colors.white38 : Colors.white,
                                fontSize: 52,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1.5,
                                fontFeatures: AppColors.tabular,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              currency,
                              style: const TextStyle(color: AppColors.nightMuted, fontSize: 22, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: _showAmountError
                        ? const Text(
                            'Saisissez un montant supérieur à 0',
                            key: ValueKey('error'),
                            style: TextStyle(color: AppColors.coral, fontWeight: FontWeight.w700),
                          )
                        : Container(
                            key: const ValueKey('pill'),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${AppCategories.getIcon(_category)}  $_category  ·  '
                              '${isToday ? "Aujourd'hui" : isYesterday ? 'Hier' : DateFormat('d MMM', 'fr_FR').format(_date)}',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                  ),
                ],
              ),
            ),

            // ---- Détails ----
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                children: [
                  TextField(
                    controller: _descriptionController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      hintText: 'Description (facultatif)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 84,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppCategories.categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final name = AppCategories.categories[i]['name']!;
                        return _CategoryOption(
                          name: name,
                          selected: name == _category,
                          onTap: () => setState(() => _category = name),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _DateChip(label: "Aujourd'hui", selected: isToday, onTap: () => setState(() => _date = today)),
                      const SizedBox(width: 8),
                      _DateChip(label: 'Hier', selected: isYesterday, onTap: () => setState(() => _date = yesterday)),
                      const SizedBox(width: 8),
                      _DateChip(
                        label: isToday || isYesterday ? 'Autre date' : DateFormat('d MMM yyyy', 'fr_FR').format(_date),
                        icon: Icons.calendar_month_outlined,
                        selected: !isToday && !isYesterday,
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ---- Pavé numérique + validation ----
            Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!keyboardOpen) _Keypad(onKey: _onKey, onClear: () => setState(() => _amount = '')),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
                            : const Icon(Icons.check_rounded),
                        label: Text(isEditing ? 'Mettre à jour' : 'Enregistrer la dépense'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  final String name;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryOption({required this.name, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = AppCategories.getColor(name);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 76,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.14) : scheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? color : scheme.outlineVariant, width: selected ? 2 : 1),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppCategories.getIcon(name), style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                      color: scheme.onSurface,
                    ),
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

class _DateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData? icon;
  final VoidCallback onTap;

  const _DateChip({required this.label, required this.selected, required this.onTap, this.icon});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = isDark ? AppColors.emeraldLight : AppColors.night;
    final selectedFg = isDark ? AppColors.night : Colors.white;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? selectedBg : scheme.surface,
          shape: StadiumBorder(side: BorderSide(color: selected ? selectedBg : scheme.outlineVariant)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: selected ? selectedFg : scheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected ? selectedFg : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onKey;
  final VoidCallback onClear;

  const _Keypad({required this.onKey, required this.onClear});

  static const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', ',', '0', '⌫'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 2.3,
      children: [
        for (final k in _keys)
          Semantics(
            button: true,
            label: k == '⌫' ? 'Effacer' : k == ',' ? 'Virgule' : k,
            child: Material(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onKey(k),
                onLongPress: k == '⌫' ? onClear : null,
                child: Center(
                  child: ExcludeSemantics(
                    child: k == '⌫'
                        ? Icon(Icons.backspace_outlined, color: scheme.onSurface)
                        : Text(
                            k,
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: scheme.onSurface),
                          ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
