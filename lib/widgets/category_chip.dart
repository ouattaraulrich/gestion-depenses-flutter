import 'package:flutter/material.dart';

class CategoryChip extends StatelessWidget {
  final String label;
  final String? icon;
  final bool selected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(icon != null ? '$icon  $label' : label),
        selected: selected,
        onSelected: (_) => onTap(),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant),
        labelStyle: TextStyle(
          color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}
