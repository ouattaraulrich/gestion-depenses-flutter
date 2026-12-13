import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/budget_dialog.dart';
import '../widgets/common.dart';
import '../widgets/export_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final expenses = context.watch<ExpenseProvider>();
    final formatter = moneyFormat(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const _Label('Budget'),
          GroupedCard(
            dividerIndent: 68,
            children: [
              _SettingRow(
                icon: Icons.savings_outlined,
                color: const Color(0xFF10B981),
                title: 'Budget mensuel',
                subtitle: expenses.globalBudget == null
                    ? 'Non défini'
                    : formatter.format(expenses.globalBudget),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showBudgetDialog(context, expenses),
              ),
              _SettingRow(
                icon: Icons.ios_share_rounded,
                color: const Color(0xFF3B82F6),
                title: 'Exporter en PDF',
                subtitle: 'Mois en cours ou historique complet',
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => ExportDialog(
                    allExpenses: expenses.allExpensesUnfiltered,
                    currency: settings.currency,
                  ),
                ),
              ),
            ],
          ),

          const _Label('Apparence'),
          GroupedCard(
            dividerIndent: 68,
            children: [
              _SettingRow(
                icon: Icons.dark_mode_outlined,
                color: const Color(0xFF6366F1),
                title: 'Mode sombre',
                subtitle: settings.isDarkMode ? 'Activé' : 'Désactivé',
                trailing: Switch(value: settings.isDarkMode, onChanged: settings.toggleDarkMode),
                onTap: () => settings.toggleDarkMode(!settings.isDarkMode),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        _IconSquare(icon: Icons.payments_outlined, color: Color(0xFFF59E0B)),
                        SizedBox(width: 16),
                        Text('Devise', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: SettingsProvider.availableCurrencies
                            .map((c) => ButtonSegment<String>(value: c, label: Text(c)))
                            .toList(),
                        selected: {settings.currency},
                        onSelectionChanged: (selection) => settings.setCurrency(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const _Label('À propos'),
          const GroupedCard(
            dividerIndent: 68,
            children: [
              _SettingRow(
                icon: Icons.lock_outline_rounded,
                color: Color(0xFF64748B),
                title: 'Données privées',
                subtitle: 'Tout reste sur cet appareil, rien n\'est envoyé en ligne',
              ),
              _SettingRow(
                icon: Icons.info_outline_rounded,
                color: Color(0xFF64748B),
                leading: AppLogo(size: 36),
                title: appName,
                subtitle: 'Version 1.0',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Fait avec ♥ par Marvin',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1),
      ),
    );
  }
}

class _IconSquare extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _IconSquare({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(11)),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Remplace la pastille d'icône quand elle est fournie (ex. le logo).
  final Widget? leading;

  const _SettingRow({
    required this.icon,
    this.leading,
    required this.color,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            leading ?? _IconSquare(icon: icon, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            if (trailing != null)
              IconTheme.merge(
                data: IconThemeData(color: theme.colorScheme.onSurfaceVariant),
                child: trailing!,
              ),
          ],
        ),
      ),
    );
  }
}
