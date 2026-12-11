import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mon_premier_app/models/expense.dart';
import 'package:mon_premier_app/models/recurring_expense.dart';
import 'package:mon_premier_app/providers/settings_provider.dart';
import 'package:mon_premier_app/utils/constants.dart';
import 'package:mon_premier_app/widgets/expense_card.dart';

void main() {
  group('Expense', () {
    test('toMap / fromMap conserve toutes les valeurs', () {
      final expense = Expense(
        id: 3,
        description: 'Taxi',
        amount: 1500.5,
        category: 'Transport',
        date: DateTime(2026, 12, 1, 10, 30),
      );

      final copy = Expense.fromMap(expense.toMap());

      expect(copy.id, 3);
      expect(copy.description, 'Taxi');
      expect(copy.amount, 1500.5);
      expect(copy.category, 'Transport');
      expect(copy.date, DateTime(2026, 12, 1, 10, 30));
    });

    test('fromMap accepte un montant entier renvoyé par SQLite', () {
      final expense = Expense.fromMap({
        'id': 1,
        'description': 'Pain',
        'amount': 500,
        'category': 'Nourriture',
        'date': '2026-12-01T00:00:00.000',
      });

      expect(expense.amount, 500.0);
    });
  });

  group('RecurringExpense', () {
    test('fromMap accepte un montant entier et un lastGeneratedMonth nul', () {
      final r = RecurringExpense.fromMap({
        'id': 2,
        'description': 'Loyer',
        'amount': 75000,
        'category': 'Maison',
        'dayOfMonth': 5,
        'startMonth': '2026-01',
        'lastGeneratedMonth': null,
      });

      expect(r.amount, 75000.0);
      expect(r.lastGeneratedMonth, isNull);
      expect(r.copyWith(lastGeneratedMonth: '2026-02').lastGeneratedMonth, '2026-02');
    });
  });

  group('AppCategories', () {
    test('getIcon renvoie l\'icône connue ou une icône par défaut', () {
      expect(AppCategories.getIcon('Transport'), '🚕');
      expect(AppCategories.getIcon('Inconnue'), '📦');
    });
  });

  testWidgets('ExpenseCard affiche description, catégorie et montant', (tester) async {
    SharedPreferences.setMockInitialValues({'currency': '€'});

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: ExpenseCard(
              expense: Expense(
                id: 1,
                description: 'Courses',
                amount: 2500,
                category: 'Nourriture',
                date: DateTime(2026, 12, 11),
              ),
              onTap: () {},
              onDelete: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Nourriture • 11/12/2026'), findsOneWidget);
    expect(find.textContaining('2'), findsWidgets);
    expect(find.textContaining('€'), findsOneWidget);
  });
}
