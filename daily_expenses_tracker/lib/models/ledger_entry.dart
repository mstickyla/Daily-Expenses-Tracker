import 'package:flutter/material.dart';

enum EntryType { expense, income }

enum TransactionCategory {
  food,
  transportation,
  school,
  shopping,
  bills,
  health,
  entertainment,
  other,
  allowance,
  salary,
  gift,
  incomeOther;

  String get label => switch (this) {
    TransactionCategory.food => 'Food',
    TransactionCategory.transportation => 'Transportation',
    TransactionCategory.school => 'School',
    TransactionCategory.shopping => 'Shopping',
    TransactionCategory.bills => 'Bills',
    TransactionCategory.health => 'Health',
    TransactionCategory.entertainment => 'Entertainment',
    TransactionCategory.other => 'Other',
    TransactionCategory.allowance => 'Allowance',
    TransactionCategory.salary => 'Salary',
    TransactionCategory.gift => 'Gift',
    TransactionCategory.incomeOther => 'Other',
  };

  IconData get icon => switch (this) {
    TransactionCategory.food => Icons.restaurant_rounded,
    TransactionCategory.transportation => Icons.directions_bus_rounded,
    TransactionCategory.school => Icons.school_rounded,
    TransactionCategory.shopping => Icons.shopping_bag_rounded,
    TransactionCategory.bills => Icons.receipt_long_rounded,
    TransactionCategory.health => Icons.health_and_safety_rounded,
    TransactionCategory.entertainment => Icons.movie_rounded,
    TransactionCategory.other || TransactionCategory.incomeOther => Icons.more_horiz_rounded,
    TransactionCategory.allowance => Icons.account_balance_wallet_rounded,
    TransactionCategory.salary => Icons.work_rounded,
    TransactionCategory.gift => Icons.card_giftcard_rounded,
  };

  Color get color => switch (this) {
    TransactionCategory.food => const Color(0xFFE78454),
    TransactionCategory.transportation => const Color(0xFF4D8A93),
    TransactionCategory.school => const Color(0xFF5874B8),
    TransactionCategory.shopping => const Color(0xFFB36B8B),
    TransactionCategory.bills => const Color(0xFF8A7659),
    TransactionCategory.health => const Color(0xFF5B9B74),
    TransactionCategory.entertainment => const Color(0xFF9473B7),
    TransactionCategory.other || TransactionCategory.incomeOther => const Color(0xFF78828B),
    TransactionCategory.allowance => const Color(0xFF478F67),
    TransactionCategory.salary => const Color(0xFF3D8292),
    TransactionCategory.gift => const Color(0xFFBE8B45),
  };

  bool get isIncomeCategory => switch (this) {
    TransactionCategory.allowance ||
    TransactionCategory.salary ||
    TransactionCategory.gift ||
    TransactionCategory.incomeOther => true,
    _ => false,
  };

  static List<TransactionCategory> forType(EntryType type) => type == EntryType.income
      ? [allowance, salary, gift, incomeOther]
      : [food, transportation, school, shopping, bills, health, entertainment, other];
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final double amount;
  final EntryType type;
  final TransactionCategory category;
  final DateTime date;
  final String note;

  Map<String, Object?> toMap() => {
    'id': id,
    'amount': amount,
    'type': type.name,
    'category': category.name,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory LedgerEntry.fromMap(Map<String, Object?> map) => LedgerEntry(
    id: map['id']! as String,
    amount: (map['amount']! as num).toDouble(),
    type: EntryType.values.byName(map['type']! as String),
    category: TransactionCategory.values.byName(map['category']! as String),
    date: DateTime.parse(map['date']! as String),
    note: map['note'] as String? ?? '',
  );
}