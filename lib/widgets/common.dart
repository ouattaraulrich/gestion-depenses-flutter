import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// Nom de l'application, tel qu'il s'affiche sous l'icône du téléphone.
const appName = 'Mes Dépenses';

/// Logo de l'application (le même que l'icône), aux coins arrondis.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo $appName',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset(
          'assets/icon/icon.png',
          width: size,
          height: size,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// Formateur monétaire selon la devise choisie dans les réglages.
NumberFormat moneyFormat(BuildContext context, {bool listen = true}) {
  final currency = listen
      ? context.watch<SettingsProvider>().currency
      : context.read<SettingsProvider>().currency;
  return NumberFormat.currency(locale: 'fr_FR', symbol: currency, decimalDigits: 0);
}

/// Met la première lettre en majuscule (« vendredi » → « Vendredi »).
String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Pastille arrondie affichant l'emoji d'une catégorie sur sa couleur.
class CategoryAvatar extends StatelessWidget {
  final String category;
  final double size;

  const CategoryAvatar({super.key, required this.category, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final color = AppCategories.getColor(category);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Text(AppCategories.getIcon(category), style: TextStyle(fontSize: size * 0.46)),
    );
  }
}

/// Titre de section avec action facultative à droite.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 12),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          ?trailing,
        ],
      ),
    );
  }
}

/// Carte regroupant plusieurs lignes séparées par de fins traits.
class GroupedCard extends StatelessWidget {
  final List<Widget> children;
  final double dividerIndent;

  const GroupedCard({super.key, required this.children, this.dividerIndent = 72});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(indent: dividerIndent, endIndent: 16),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// État vide illustré : icône, titre, explication et action facultative.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Icon(icon, size: 44, color: theme.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(height: 20),
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
          ),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// Bloc « héros » bleu nuit utilisé en haut des écrans de synthèse.
class HeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const HeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppTheme.radius + 4),
      ),
      child: DefaultTextStyle.merge(style: const TextStyle(color: Colors.white), child: child),
    );
  }
}
