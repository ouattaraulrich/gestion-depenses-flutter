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

  /// Couleur propre à chaque catégorie (avatars, graphiques).
  static const Map<String, Color> _colors = {
    'Nourriture': Color(0xFFF57C00),
    'Transport': Color(0xFF1E88E5),
    'Maison': Color(0xFF8E24AA),
    'Études': Color(0xFF3949AB),
    'Internet': Color(0xFF00ACC1),
    'Factures': Color(0xFFF9A825),
    'Loisirs': Color(0xFFE53935),
    'Santé': Color(0xFFD81B60),
    'Vêtements': Color(0xFF43A047),
    'Autres': Color(0xFF78909C),
  };

  static String getIcon(String category) {
    final found = categories.firstWhere(
      (c) => c['name'] == category,
      orElse: () => {'name': category, 'icon': '📦'},
    );
    return found['icon']!;
  }

  static Color getColor(String category) => _colors[category] ?? const Color(0xFF78909C);
}
