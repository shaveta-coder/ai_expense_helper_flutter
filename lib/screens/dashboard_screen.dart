import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/summary_card.dart';
import '../widgets/category_chart.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int)? onTabChange;
  const DashboardScreen({super.key, this.onTabChange});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.expenses.isEmpty) {
          return _buildEmptyState();
        }
        return RefreshIndicator(
          onRefresh: provider.loadExpenses,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('📊 Overview'),
                const SizedBox(height: 10),
                _buildGreetingBanner(context),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    _tappableCard(
                      SummaryCard(label: 'TOTAL SPEND', value: '₹${provider.totalSpend.toStringAsFixed(0)}', emoji: '₹', borderColor: AppTheme.accent),
                      1,
                    ),
                    _tappableCard(
                      SummaryCard(label: "TODAY'S SPEND", value: '₹${provider.todaySpend.toStringAsFixed(0)}', emoji: '📅', borderColor: AppTheme.accentBlue),
                      1,
                    ),
                    _tappableCard(
                      SummaryCard(label: 'TOP CATEGORY', value: provider.topCategory, emoji: '🏆', borderColor: AppTheme.accentOrange),
                      2,
                    ),
                    _tappableCard(
                      SummaryCard(label: 'TOTAL ENTRIES', value: '${provider.expenses.length}', emoji: '🧾', borderColor: AppTheme.accentPurple),
                      2,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _sectionTitle('📈 Spending by Category'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.cardDecoration(),
                  child: CategoryChart(categoryTotals: provider.categoryTotals),
                ),
                const SizedBox(height: 24),
                _sectionTitle('🤖 Saving Suggestions'),
                const SizedBox(height: 10),
                _buildSuggestions(provider.suggestions),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Tappable card wrapper ─────────────────────────────────────────────────
  Widget _tappableCard(Widget card, int tabIndex) {
    return GestureDetector(
      onTap: () => onTabChange?.call(tabIndex),
      child: Stack(
        children: [
          card,
          Positioned(
            right: 8, bottom: 8,
            child: Icon(
              tabIndex == 1 ? Icons.add_circle_outline : Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  // ── Greeting banner ───────────────────────────────────────────────────────
  Widget _buildGreetingBanner(BuildContext context) {
    final userName = context.read<AuthProvider>().userName ?? 'User';
    final firstName = userName.split(' ').first;
    final colors = _getColors();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: colors.last.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getGreeting()}, $firstName! ${_getEmoji()}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text("Here's your spending overview", style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Center(
              child: Text('₹', style: TextStyle(fontSize: 26, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getEmoji() {
    final h = DateTime.now().hour;
    if (h < 12) return '☀️';
    if (h < 17) return '🌤️';
    return '🌙';
  }

  List<Color> _getColors() {
    final h = DateTime.now().hour;
    if (h < 12) return [const Color(0xFFFF6B6B), const Color(0xFFFFD93D)];
    if (h < 17) return [const Color(0xFF4776E6), const Color(0xFF8E54E9)];
    return [const Color(0xFF0f3460), const Color(0xFF533483)];
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📭', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          const Text('No expenses yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textGrey)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => onTabChange?.call(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(20)),
              child: const Text('+ Add First Expense', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(List<String> tips) {
    if (tips.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
        child: const Row(
          children: [
            Text('🎉', style: TextStyle(fontSize: 20)),
            SizedBox(width: 10),
            Expanded(child: Text('Great job! Spending looks balanced. No red flags detected!', style: TextStyle(fontSize: 13, color: Color(0xFF2E7D32), fontWeight: FontWeight.w500))),
          ],
        ),
      );
    }
    return Column(children: tips.map((tip) => _suggestionCard(tip)).toList());
  }

  Widget _suggestionCard(String tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFF667eea).withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Expanded(child: Text(tip, style: const TextStyle(fontSize: 13, color: Colors.white, height: 1.4))),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark));
  }
}
