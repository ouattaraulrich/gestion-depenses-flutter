import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const _SectionLabel('Apparence'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              title: const Text('Mode sombre'),
              subtitle: const Text('Thème foncé, plus reposant le soir'),
              secondary: const Icon(Icons.dark_mode_outlined),
              value: settings.isDarkMode,
              onChanged: settings.toggleDarkMode,
            ),
          ),

          const _SectionLabel('Devise'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Utilisée pour afficher tous les montants',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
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
          ),

          const _SectionLabel('À propos'),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Gestion Dépenses'),
              subtitle: Text('Version 1.0 · Données enregistrées uniquement sur cet appareil'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
