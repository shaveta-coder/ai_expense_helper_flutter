// lib/services/budget_alert_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// Checks if any category exceeds its monthly budget after adding an expense.
// Returns a list of alert messages for categories that are over budget.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

class BudgetAlertService {
  /// Check if the newly added expense causes any category to exceed budget.
  /// Returns list of (category, spent, budget) tuples that are over.
  static Future<List<Map<String, dynamic>>> checkBudget({
    required List<Expense> expenses,
    required String addedCategory,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final alerts = <Map<String, dynamic>>[];

    // Only check the category of the expense just added
    final budget = prefs.getDouble('budget_$addedCategory') ?? 0;
    if (budget <= 0) return alerts; // No budget set for this category

    // Calculate this month's spend for the category
    final now = DateTime.now();
    final monthSpend = expenses
        .where((e) =>
            e.category == addedCategory &&
            DateTime.tryParse(e.date)?.month == now.month &&
            DateTime.tryParse(e.date)?.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);

    if (monthSpend > budget) {
      alerts.add({
        'category': addedCategory,
        'spent': monthSpend,
        'budget': budget,
        'overage': monthSpend - budget,
      });
    }

    return alerts;
  }

  /// Generate a voice message for a budget alert.
  static String getAlertMessage(Map<String, dynamic> alert) {
    final category = (alert['category'] as String)
        .replaceAll(RegExp(r'[^\w\s]'), '') // remove emoji
        .trim();
    final spent = (alert['spent'] as double).toStringAsFixed(0);
    final budget = (alert['budget'] as double).toStringAsFixed(0);
    final overage = (alert['overage'] as double).toStringAsFixed(0);

    return 'Warning! You have exceeded your $category budget. '
        'You spent ₹$spent this month against a budget of ₹$budget. '
        'You are over by ₹$overage. Consider reducing your $category expenses.';
  }
}
