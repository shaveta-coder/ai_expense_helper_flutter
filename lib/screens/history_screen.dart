import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../widgets/expense_tile.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends StatefulWidget {
  final Function(Expense) onEditExpense;
  const HistoryScreen({super.key, required this.onEditExpense});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedCategory = 'All';
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final allExpenses = provider.expenses;
        final categories = ['All', ...{...allExpenses.map((e) => e.category)}];

        final filtered = allExpenses.where((e) {
          final matchCat = _selectedCategory == 'All' || e.category == _selectedCategory;
          final matchSearch = _searchQuery.isEmpty ||
              e.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              e.category.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchCat && matchSearch;
        }).toList();

        return Column(
          children: [
            // ── Search bar (always visible) ──────────────────────────────
            Container(
              color: AppTheme.primary,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                cursorColor: Colors.white,
                decoration: InputDecoration(
                  hintText: 'Search by description or category...',
                  hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (v) => setState(() => _searchQuery = v),
              ),
            ),

            // ── Category filter chips ────────────────────────────────────
            if (allExpenses.isNotEmpty)
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final isSelected = cat == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat,
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : AppTheme.textDark,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          )),
                        selected: isSelected,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                        selectedColor: AppTheme.primary,
                        backgroundColor: Colors.white,
                        checkmarkColor: Colors.white,
                        side: BorderSide(color: isSelected ? AppTheme.primary : const Color(0xFFE0E0E0)),
                      ),
                    );
                  },
                ),
              ),

            // ── Count + Clear all ────────────────────────────────────────
            if (allExpenses.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${filtered.length} result${filtered.length == 1 ? '' : 's'}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                    TextButton.icon(
                      onPressed: () => _confirmClearAll(context, provider),
                      icon: const Icon(Icons.delete_sweep_outlined, size: 16, color: Colors.red),
                      label: const Text('Clear All', style: TextStyle(fontSize: 12, color: Colors.red)),
                    ),
                  ],
                ),
              ),

            // ── Expense list ─────────────────────────────────────────────
            Expanded(
              child: allExpenses.isEmpty
                  ? _buildEmptyState()
                  : filtered.isEmpty
                      ? _buildNoMatchState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16, top: 4),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final expense = filtered[index];
                            return GestureDetector(
                              onTap: () => widget.onEditExpense(expense),
                              child: ExpenseTile(
                                expense: expense,
                                onDelete: () => provider.deleteExpense(expense.id!),
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmClearAll(BuildContext context, ExpenseProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Clear All Expenses?'),
        content: const Text('This will permanently delete all expense records.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade400),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await provider.clearAll();
      setState(() => _selectedCategory = 'All');
    }
  }

  Widget _buildEmptyState() => const Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text('🗂️', style: TextStyle(fontSize: 48)),
      SizedBox(height: 12),
      Text('No expenses yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textGrey)),
      SizedBox(height: 6),
      Text('Add expenses using the + tab', style: TextStyle(fontSize: 12, color: Colors.grey)),
    ]),
  );

  Widget _buildNoMatchState() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🔍', style: TextStyle(fontSize: 40)),
      const SizedBox(height: 12),
      Text('No results for "$_searchQuery"', style: const TextStyle(fontSize: 14, color: AppTheme.textGrey)),
      const SizedBox(height: 8),
      TextButton(
        onPressed: () {
          _searchController.clear();
          setState(() => _searchQuery = '');
        },
        child: const Text('Clear Search'),
      ),
    ]),
  );
}
