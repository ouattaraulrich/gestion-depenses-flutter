import 'package:flutter/material.dart';
import '../providers/expense_provider.dart';

/// Ouvre la boîte de dialogue de saisie du budget mensuel global.
Future<void> showBudgetDialog(BuildContext context, ExpenseProvider provider) async {
  final controller = TextEditingController(
    text: provider.globalBudget?.toStringAsFixed(0) ?? '',
  );

  final value = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.savings_outlined),
      title: const Text('Budget du mois'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fixez un plafond de dépenses. La jauge de l\'accueil vous indiquera où vous en êtes.',
            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Montant'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () {
            final parsed = double.tryParse(controller.text.replaceAll(',', '.').replaceAll(' ', ''));
            Navigator.pop(ctx, parsed != null && parsed > 0 ? parsed : null);
          },
          child: const Text('Enregistrer'),
        ),
      ],
    ),
  );
  controller.dispose();

  if (value != null) await provider.setGlobalBudget(value);
}
