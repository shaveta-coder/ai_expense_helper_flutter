// lib/screens/add_expense_screen.dart
// ─────────────────────────────────────────────────────────────────────────────
// Form to add a new expense.
// Fields: amount, description (dropdown + custom), date.
// Auto-categorises on save.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../services/categorizer.dart';
import '../services/budget_alert_service.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../theme/app_theme.dart';

// ── Dropdown options (same as Streamlit version) ────────────────────────────
const List<String> _descriptionOptions = [
  '── 🍔 Food ──',
  'Swiggy order', 'Zomato order', 'Food court', 'Restaurant dinner',
  'Cafe / Coffee', 'Canteen / Mess', 'Dhaba meal', 'Tiffin',
  'Bakery / Snacks', 'Biryani', 'Pizza', 'Juice / Tea',
  '── 🚗 Travel ──',
  'Uber ride', 'Ola cab', 'Rapido bike', 'Auto rickshaw',
  'Bus / Metro', 'Train ticket', 'Petrol / Fuel', 'Parking',
  'Flight ticket', 'Toll charge',
  '── 🛒 Shopping ──',
  'Amazon order', 'Flipkart order', 'Myntra clothes', 'Meesho order',
  'Mall shopping', 'Clothes / Shoes', 'Electronics', 'Gift purchase',
  '── 🎬 Entertainment ──',
  'Netflix subscription', 'Hotstar subscription', 'Spotify subscription',
  'Movie ticket', 'Concert / Event', 'Gaming', 'YouTube Premium',
  '── 💊 Health ──',
  'Pharmacy / Medicine', 'Doctor consultation', 'Gym membership',
  'Diagnostic / Lab test', 'Vitamin / Supplement', 'Yoga class',
  '── 🏠 Bills ──',
  'Electricity bill', 'Rent payment', 'Internet / WiFi bill',
  'Mobile recharge', 'Gas / LPG cylinder', 'Insurance premium', 'EMI',
  '── 🥦 Groceries ──',
  'Blinkit order', 'Zepto order', 'BigBasket order',
  'Vegetables / Fruits', 'Milk / Dairy', 'Rice / Dal / Atta',
  '── 📚 Education ──',
  'Udemy course', 'Coursera course', 'Books / Stationery',
  'Tuition / Coaching fees', 'Workshop / Seminar',
  '── 📦 Others ──',
  'Other (type below)',
];

bool _isHeader(String s) => s.startsWith('──');

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountController  = TextEditingController();
  final _customController  = TextEditingController();
  final _formKey            = GlobalKey<FormState>();

  String  _selectedDesc = 'Swiggy order';
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _customController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    // Determine final description
    final description = _selectedDesc == 'Other (type below)'
        ? _customController.text.trim()
        : _selectedDesc;

    if (description.isEmpty) {
      _showSnack('Please enter a description', isError: true);
      return;
    }

    setState(() => _isSaving = true);

    final amount   = double.parse(_amountController.text.trim());
    final date     = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final category = Categorizer.categorize(description);

    final expense = Expense(
      amount: amount,
      description: description,
      date: date,
      category: category,
    );

    await context.read<ExpenseProvider>().addExpense(expense);

    // Check budget alerts
    final alerts = await BudgetAlertService.checkBudget(
      expenses: context.read<ExpenseProvider>().expenses,
      addedCategory: category,
    );

    if (alerts.isNotEmpty && mounted) {
      final tts = FlutterTts();
      await tts.setLanguage('en-IN');
      await tts.setSpeechRate(0.45);
      for (final alert in alerts) {
        final msg = BudgetAlertService.getAlertMessage(alert);
        await tts.speak(msg.replaceAll(RegExp(r'[^\x00-\x7F]'), ''));
        if (mounted) {
          final spent = (alert['spent'] as double).toStringAsFixed(0);
          final budget = (alert['budget'] as double).toStringAsFixed(0);
          final overage = (alert['overage'] as double).toStringAsFixed(0);
          final cat = alert['category'] as String;
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(children: [
                Text('Warning!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Category: ' + cat, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Spent: Rs.' + spent, style: const TextStyle(color: Colors.red)),
                  Text('Budget: Rs.' + budget, style: const TextStyle(color: Colors.green)),
                  Text('Over by: Rs.' + overage, style: const TextStyle(color: Colors.orange)),
                ],
              ),
              actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Got it!'))],
            ),
          );
        }
      }
    }

        setState(() => _isSaving = false);

    // Reset form
    _amountController.clear();
    _customController.clear();
    setState(() {
      _selectedDesc = 'Swiggy order';
      _selectedDate = DateTime.now();
    });

    _showSnack('✅ Saved as $category');
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade400 : AppTheme.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── Amount ───────────────────────────────────────────────────
            _fieldLabel('💵 Amount (₹)'),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                hintText: 'e.g. 250',
                prefixText: '₹  ',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter an amount';
                final n = double.tryParse(v.trim());
                if (n == null || n <= 0) return 'Enter a valid amount';
                return null;
              },
            ),

            const SizedBox(height: 18),

            // ── Description dropdown ─────────────────────────────────────
            _fieldLabel('📝 Description'),
            DropdownButtonFormField<String>(
              value: _selectedDesc,
              isExpanded: true,
              decoration: const InputDecoration(hintText: 'Select a description'),
              items: _descriptionOptions.map((option) {
                final isHeader = _isHeader(option);
                return DropdownMenuItem<String>(
                  value: option,
                  enabled: !isHeader,
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: isHeader ? 12 : 14,
                      color: isHeader
                          ? AppTheme.textGrey
                          : AppTheme.textDark,
                      fontWeight: isHeader
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null && !_isHeader(value)) {
                  setState(() => _selectedDesc = value);
                }
              },
            ),

            // Custom input — shown only when "Other" is selected
            if (_selectedDesc == 'Other (type below)') ...[
              const SizedBox(height: 12),
              _fieldLabel('✏️ Custom Description'),
              TextFormField(
                controller: _customController,
                decoration: const InputDecoration(
                  hintText: 'e.g. Birthday cake, Office supplies…',
                ),
                validator: (v) {
                  if (_selectedDesc == 'Other (type below)' &&
                      (v == null || v.trim().isEmpty)) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 18),

            // ── Date picker ───────────────────────────────────────────────
            _fieldLabel('📅 Date'),
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppTheme.textGrey),
                    const SizedBox(width: 10),
                    Text(
                      DateFormat('dd MMM yyyy').format(_selectedDate),
                      style: const TextStyle(
                          fontSize: 14, color: AppTheme.textDark),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ── Save button ───────────────────────────────────────────────
            ElevatedButton(
              onPressed: _isSaving ? null : _saveExpense,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Add Expense ✅'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
    );
  }
}
