// lib/providers/expense_provider.dart
// ─────────────────────────────────────────────────────────────────────────────
// Central state manager using Flutter's Provider package.
// All screens read from and write to this provider.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/db_helper.dart';
import '../services/suggestion_service.dart';

class ExpenseProvider extends ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isLoading = false;

  // ── Getters ──────────────────────────────────────────────────────────────

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  /// Total of all expenses
  double get totalSpend =>
      _expenses.fold(0.0, (sum, e) => sum + e.amount);

  /// Today's total spend
  double get todaySpend {
    final today = _todayStr();
    return _expenses
        .where((e) => e.date == today)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Category with highest total spend
  String get topCategory {
    if (_expenses.isEmpty) return '—';
    final totals = categoryTotals;
    return totals.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Map of category → total amount
  Map<String, double> get categoryTotals {
    final Map<String, double> totals = {};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    // Sort by value descending
    final sorted = Map.fromEntries(
      totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  /// AI saving suggestions based on current expenses
  List<String> get suggestions =>
      SuggestionService.generateSuggestions(_expenses);

  // ── Actions ──────────────────────────────────────────────────────────────

  /// Load all expenses from SQLite into memory
  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();

    _expenses = await DBHelper.instance.getAllExpenses();

    _isLoading = false;
    notifyListeners();
  }

  /// Save a new expense to DB and refresh state
  Future<void> addExpense(Expense expense) async {
    await DBHelper.instance.insertExpense(expense);
    await loadExpenses();
  }

  /// Delete an expense by id and refresh state
  Future<void> deleteExpense(int id) async {
    await DBHelper.instance.deleteExpense(id);
    await loadExpenses();
  }

  /// Delete all expenses
  Future<void> clearAll() async {
    await DBHelper.instance.clearAll();
    await loadExpenses();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }
}
