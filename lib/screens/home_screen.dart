import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../services/categorizer.dart';
import 'dashboard_screen.dart';
import 'add_expense_screen.dart';
import 'history_screen.dart';
import 'budget_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'sia_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _titles = [
    '₹ Dashboard',
    '➕ Add Expense',
    '🗂️ History',
    '🤖 Sia',
    '📊 Budgets',
    '👤 Profile',
  ];

  void _showEditExpenseSheet(BuildContext context, Expense expense) {
    final amountController = TextEditingController(text: expense.amount.toStringAsFixed(0));
    final descController = TextEditingController(text: expense.description);
    DateTime selectedDate = DateTime.tryParse(expense.date) ?? DateTime.now();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('✏️ Edit Expense',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Amount', prefixText: '₹ '),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Enter amount';
                      if (double.tryParse(v) == null) return 'Invalid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (v) => v == null || v.isEmpty ? 'Enter description' : null,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(primary: AppTheme.primary)),
                          child: child!,
                        ),
                      );
                      if (picked != null) setModalState(() => selectedDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 18, color: AppTheme.textGrey),
                          const SizedBox(width: 10),
                          Text(DateFormat('dd MMM yyyy').format(selectedDate),
                            style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      final newDesc = descController.text.trim();
                      final updated = expense.copyWith(
                        amount: double.parse(amountController.text),
                        description: newDesc,
                        date: DateFormat('yyyy-MM-dd').format(selectedDate),
                        category: Categorizer.categorize(newDesc),
                      );
                      await context.read<ExpenseProvider>().deleteExpense(expense.id!);
                      await context.read<ExpenseProvider>().addExpense(updated);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: const Text('✅ Expense updated!'),
                          backgroundColor: AppTheme.accent,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ));
                      }
                    },
                    child: const Text('Save Changes ✅'),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Drawer ────────────────────────────────────────────────────────────────
  Widget _buildDrawer(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final expenses = context.watch<ExpenseProvider>();
    final name = auth.userName ?? 'User';
    final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase();

    return Drawer(
      child: Column(
        children: [
          // Drawer header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1a1a2e), Color(0xFF0f3460)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 60, height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4776E6), Color(0xFF8E54E9)],
                    ),
                  ),
                  child: Center(
                    child: Text(initials,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(name,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                Text(auth.userEmail ?? '',
                  style: const TextStyle(fontSize: 12, color: Colors.white60)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${expenses.expenses.length} expenses  ·  ₹${expenses.totalSpend.toStringAsFixed(0)} total',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),

          // Menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _drawerItem(context, Icons.dashboard, 'Dashboard', 0, const Color(0xFF6C63FF)),
                _drawerItem(context, Icons.add_circle_outline, 'Add Expense', 1, const Color(0xFF4CAF50)),
                _drawerItem(context, Icons.history, 'History', 2, const Color(0xFFFF9800)),
                _drawerItem(context, Icons.mic, 'Hey Sia 🤖', 3, const Color(0xFF764ba2)),
                _drawerItem(context, Icons.pie_chart, 'Monthly Budgets', 4, const Color(0xFFF44336)),
                _drawerItem(context, Icons.person, 'My Profile', 5, const Color(0xFF00BCD4)),
                const Divider(indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                  onTap: () async {
                    Navigator.pop(context);
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        title: const Text('Logout?'),
                        content: const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Logout'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      await context.read<AuthProvider>().logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          // Version footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('AI Expense Helper v1.0',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(BuildContext context, IconData icon, String title, int tabIndex, Color color) {
    final isActive = _currentIndex == tabIndex;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? color : Colors.grey.shade600, size: 22),
        title: Text(title,
          style: TextStyle(
            color: isActive ? color : AppTheme.textDark,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          )),
        trailing: isActive ? Container(
          width: 6, height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ) : null,
        onTap: () {
          Navigator.pop(context);
          setState(() => _currentIndex = tabIndex);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(onTabChange: (index) => setState(() => _currentIndex = index)),
      const AddExpenseScreen(),
      HistoryScreen(onEditExpense: (expense) => _showEditExpenseSheet(context, expense)),
      const SiaScreen(),
      const BudgetScreen(),
      const ProfileScreen(),
    ];

    final isHome = _currentIndex == 0;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context),
      appBar: AppBar(
        titleSpacing: 0,
        // Leading: hamburger on dashboard, back arrow on all other screens
        leading: isHome
            ? IconButton(
                icon: const Icon(Icons.menu, color: Colors.white, size: 26),
                tooltip: 'Menu',
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                tooltip: 'Back',
                onPressed: () => setState(() => _currentIndex = 0),
              ),
        title: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(_titles[_currentIndex]),
        ),
        actions: [
          // Logout pill — only on Dashboard
          if (isHome)
            GestureDetector(
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Logout?'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<AuthProvider>().logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                    (_) => false,
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.only(right: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.logout, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('Logout', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.dashboard, color: Color(0xFF6C63FF)),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.add_circle, color: Color(0xFF4CAF50)),
            label: 'Add',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.history, color: Color(0xFFFF9800)),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.mic_none, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.mic, color: Color(0xFF764ba2)),
            label: 'Sia',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.pie_chart, color: Color(0xFFF44336)),
            label: 'Budgets',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline, color: Color(0xFFAAAAAA)),
            activeIcon: Icon(Icons.person, color: Color(0xFF00BCD4)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
