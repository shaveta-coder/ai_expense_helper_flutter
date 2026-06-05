import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final Map<String, TextEditingController> _controllers = {};
  Map<String, double> _budgets = {};
  bool _isLoading = true;

  final List<Map<String, dynamic>> _categories = [
    {'name': '🍔 Food', 'color': Color(0xFF4CAF50)},
    {'name': '🚗 Travel', 'color': Color(0xFF2196F3)},
    {'name': '🛒 Shopping', 'color': Color(0xFFFF9800)},
    {'name': '🎬 Entertainment', 'color': Color(0xFF9C27B0)},
    {'name': '💊 Health', 'color': Color(0xFFF44336)},
    {'name': '🏠 Bills', 'color': Color(0xFF00BCD4)},
    {'name': '🥦 Groceries', 'color': Color(0xFF8BC34A)},
    {'name': '📚 Education', 'color': Color(0xFFFF5722)},
    {'name': '📦 Others', 'color': Color(0xFF607D8B)},
  ];

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, double> loaded = {};
    for (final cat in _categories) {
      final key = 'budget_${cat['name']}';
      loaded[cat['name'] as String] = prefs.getDouble(key) ?? 0;
    }
    setState(() {
      _budgets = loaded;
      for (final cat in _categories) {
        final name = cat['name'] as String;
        _controllers[name] = TextEditingController(
          text: _budgets[name] == 0 ? '' : _budgets[name]!.toStringAsFixed(0),
        );
      }
      _isLoading = false;
    });
  }

  Future<void> _saveBudgets() async {
    final prefs = await SharedPreferences.getInstance();
    for (final cat in _categories) {
      final name = cat['name'] as String;
      final val = double.tryParse(_controllers[name]?.text ?? '') ?? 0;
      await prefs.setDouble('budget_$name', val);
      _budgets[name] = val;
    }
    setState(() {});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Budgets saved successfully!'),
      backgroundColor: AppTheme.accent,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  void dispose() {
    for (final c in _controllers.values) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoryTotals = context.watch<ExpenseProvider>().categoryTotals;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Monthly Budgets'),

      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4776E6), Color(0xFF8E54E9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Set Monthly Budgets', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        SizedBox(height: 4),
                        Text('Set limits per category to track overspending', style: TextStyle(fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Category budget list
                  ..._categories.map((cat) {
                    final name = cat['name'] as String;
                    final color = cat['color'] as Color;
                    final spent = categoryTotals[name] ?? 0;
                    final budget = _budgets[name] ?? 0;
                    final progress = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
                    final isOver = budget > 0 && spent > budget;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: isOver ? Border.all(color: Colors.red.shade300, width: 1.5) : null,
                        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                              ),
                              if (isOver)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
                                  child: Text('Over budget!', style: TextStyle(fontSize: 10, color: Colors.red.shade600, fontWeight: FontWeight.w600)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controllers[name],
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: 'Set budget',
                                    prefixText: '₹ ',
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('₹${spent.toStringAsFixed(0)} spent', style: TextStyle(fontSize: 11, color: isOver ? Colors.red : AppTheme.textGrey)),
                                  if (budget > 0)
                                    Text('of ₹${budget.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                                ],
                              ),
                            ],
                          ),
                          if (budget > 0) ...[
                            const SizedBox(height: 10),
                            Stack(
                              children: [
                                Container(height: 6, decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10))),
                                FractionallySizedBox(
                                  widthFactor: progress,
                                  child: Container(height: 6, decoration: BoxDecoration(color: isOver ? Colors.red : color, borderRadius: BorderRadius.circular(10))),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${(progress * 100).toStringAsFixed(0)}% used', style: TextStyle(fontSize: 10, color: isOver ? Colors.red : AppTheme.textGrey)),
                          ],
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _saveBudgets,
                    child: const Text('Save Budgets ✅'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
