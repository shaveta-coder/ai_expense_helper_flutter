// lib/widgets/category_chart.dart
// ─────────────────────────────────────────────────────────────────────────────
// Category spending chart.
// Uses custom horizontal bars (beginner-friendly, no complex fl_chart API).
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryChart extends StatelessWidget {
  final Map<String, double> categoryTotals;

  const CategoryChart({super.key, required this.categoryTotals});

  @override
  Widget build(BuildContext context) {
    if (categoryTotals.isEmpty) {
      return const Center(
        child: Text('No data yet', style: TextStyle(color: AppTheme.textGrey)),
      );
    }

    final maxAmount = categoryTotals.values.reduce((a, b) => a > b ? a : b);
    final colors = AppTheme.categoryColors;

    return Column(
      children: categoryTotals.entries.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final category = entry.value.key;
        final amount = entry.value.value;
        final ratio = maxAmount > 0 ? amount / maxAmount : 0.0;
        final color = colors[index % colors.length];

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              // Category label
              SizedBox(
                width: 90,
                child: Text(
                  category,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textDark),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),

              // Bar
              Expanded(
                child: Stack(
                  children: [
                    // Background track
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    // Filled portion
                    FractionallySizedBox(
                      widthFactor: ratio.clamp(0.02, 1.0),
                      child: Container(
                        height: 20,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Amount label
              SizedBox(
                width: 60,
                child: Text(
                  '₹${amount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
