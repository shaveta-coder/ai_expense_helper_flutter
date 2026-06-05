// lib/models/expense.dart
// ─────────────────────────────────────────────────────────────────────────────
// Data model for a single expense entry.
// toMap() / fromMap() are used for SQLite read/write.
// ─────────────────────────────────────────────────────────────────────────────

class Expense {
  final int? id;           // null until saved to DB
  final double amount;
  final String description;
  final String date;       // stored as 'yyyy-MM-dd' string
  final String category;

  const Expense({
    this.id,
    required this.amount,
    required this.description,
    required this.date,
    required this.category,
  });

  /// Convert to a Map for inserting into SQLite
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'amount': amount,
      'description': description,
      'date': date,
      'category': category,
    };
  }

  /// Create an Expense from a SQLite row Map
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String,
      date: map['date'] as String,
      category: map['category'] as String,
    );
  }

  /// Copy with updated fields (useful for editing)
  Expense copyWith({
    int? id,
    double? amount,
    String? description,
    String? date,
    String? category,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      category: category ?? this.category,
    );
  }
}
