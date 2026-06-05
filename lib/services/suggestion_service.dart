// lib/services/suggestion_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// Rule-based saving suggestions — same 6 rules as the Python version.
// Future scope: replace with Claude API call.
// ─────────────────────────────────────────────────────────────────────────────

import '../models/expense.dart';

class SuggestionService {
  // Weekly spend limits per category (in ₹)
  static const Map<String, double> _weeklyLimits = {
    '🍔 Food':          1500,
    '🛒 Shopping':      2000,
    '🎬 Entertainment': 1000,
    '🚗 Travel':        1200,
    '💊 Health':        2000,
    '📚 Education':     3000,
    '🥦 Groceries':     2500,
    '🏠 Bills':         5000,
    '📦 Others':        1000,
  };

  static const Map<String, String> _categoryTips = {
    '🍔 Food':
        'Food expenses are high this week. Try meal-prepping at home 2–3 days a week — it can cut food costs by 40%.',
    '🛒 Shopping':
        'Shopping spend is above average. Try the 24-hour rule — wait a day before making non-essential purchases.',
    '🎬 Entertainment':
        'Entertainment spend is climbing. Review your active subscriptions — you might be paying for services you rarely use.',
    '🚗 Travel':
        'Travel costs are significant. Try public transport or carpooling a few times a week to reduce cab expenses.',
    '💊 Health':
        'Health spending is notable. Investing in preventive care is great — just ensure it fits your monthly budget.',
    '🥦 Groceries':
        'Grocery spend is on the higher side. Making a weekly shopping list and buying in bulk can help.',
    '📦 Others':
        'You have significant untracked expenses. Try adding more specific descriptions so patterns become clearer.',
  };

  /// Analyse expenses and return a list of actionable tips.
  static List<String> generateSuggestions(List<Expense> expenses) {
    if (expenses.isEmpty) return [];

    final suggestions = <String>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekAgo = today.subtract(const Duration(days: 7));
    final todayStr = _dateStr(today);

    // ── Rule 1: High daily spend ─────────────────────────────────────────
    final todaySpend = expenses
        .where((e) => e.date == todayStr)
        .fold(0.0, (sum, e) => sum + e.amount);
    if (todaySpend > 500) {
      suggestions.add(
        'You\'ve spent ₹${todaySpend.toStringAsFixed(0)} today — above the ₹500 '
        'daily threshold. Consider pausing non-essential purchases.',
      );
    }

    // ── Rule 2: Category exceeds weekly limit ────────────────────────────
    final weeklyExpenses = expenses.where((e) {
      final d = DateTime.tryParse(e.date);
      return d != null && !d.isBefore(weekAgo);
    }).toList();

    final Map<String, double> weeklyTotals = {};
    for (final e in weeklyExpenses) {
      weeklyTotals[e.category] = (weeklyTotals[e.category] ?? 0) + e.amount;
    }

    for (final entry in weeklyTotals.entries) {
      final limit = _weeklyLimits[entry.key] ?? 1000;
      if (entry.value > limit) {
        final tip = _categoryTips[entry.key] ??
            '${entry.key} expenses (₹${entry.value.toStringAsFixed(0)}) '
                'exceeded the weekly limit of ₹${limit.toStringAsFixed(0)}.';
        suggestions.add(tip);
      }
    }

    // ── Rule 3: Spending almost every day this week ──────────────────────
    final uniqueDays = weeklyExpenses.map((e) => e.date).toSet().length;
    if (uniqueDays >= 6) {
      suggestions.add(
        'You\'ve recorded expenses on almost every day this week. '
        'Try designating 1–2 no-spend days per week to build a savings habit.',
      );
    }

    // ── Rule 4: Single large transaction ────────────────────────────────
    if (expenses.isNotEmpty) {
      final maxExpense = expenses.reduce((a, b) => a.amount > b.amount ? a : b);
      if (maxExpense.amount > 3000) {
        suggestions.add(
          'You have a large transaction of ₹${maxExpense.amount.toStringAsFixed(0)} '
          '(${maxExpense.description}). For big purchases, always compare prices across platforms.',
        );
      }
    }

    // ── Rule 5: Food ordered 3+ times today ─────────────────────────────
    final todayFoodCount = expenses
        .where((e) => e.date == todayStr && e.category == '🍔 Food')
        .length;
    if (todayFoodCount >= 3) {
      suggestions.add(
        'You\'ve ordered food 3+ times today. '
        'Consider cooking at home for at least one meal — it saves both money and time.',
      );
    }

    // ── Rule 6: Positive reinforcement ───────────────────────────────────
    final total = expenses.fold(0.0, (sum, e) => sum + e.amount);
    if (total < 500 && expenses.length >= 3) {
      suggestions.add(
        '🌟 Excellent tracking! Your total spending is very low. '
        'Keep it up — even ₹50 saved daily compounds to ₹18,000+ a year.',
      );
    }

    return suggestions;
  }

  static String _dateStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
