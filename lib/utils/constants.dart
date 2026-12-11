import 'package:flutter/material.dart';

class AppCategories {
  static const List<Map<String, String>> categories = [
    {'name': 'Nourriture', 'icon': '🍔'},
    {'name': 'Transport', 'icon': '🚕'},
    {'name': 'Maison', 'icon': '🏠'},
    {'name': 'Études', 'icon': '📚'},
    {'name': 'Internet', 'icon': '📱'},
    {'name': 'Factures', 'icon': '💡'},
    {'name': 'Loisirs', 'icon': '🎮'},
    {'name': 'Santé', 'icon': '❤️'},
    {'name': 'Vêtements', 'icon': '👕'},
    {'name': 'Autres', 'icon': '📦'},
  ];

  /// Couleur propre à chaque catégorie (pastilles, graphiques) :
  /// dix teintes bien séparées sur le cercle chromatique.
  static const Map<String, Color> _colors = {
    'Nourriture': Color(0xFFF59E0B),
    'Factures': Color(0xFFF97316),
    'Santé': Color(0xFFEF4444),
    'Loisirs': Color(0xFFEC4899),
    'Maison': Color(0xFF8B5CF6),
    'Études': Color(0xFF6366F1),
    'Transport': Color(0xFF3B82F6),
    'Internet': Color(0xFF06B6D4),
    'Vêtements': Color(0xFF14B8A6),
    'Autres': Color(0xFF64748B),
  };

  static String getIcon(String category) {
    final found = categories.firstWhere(
      (c) => c['name'] == category,
      orElse: () => {'name': category, 'icon': '📦'},
    );
    return found['icon']!;
  }

  static Color getColor(String category) => _colors[category] ?? const Color(0xFF64748B);
}
