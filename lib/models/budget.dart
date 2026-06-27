// lib/models/budget.dart

import 'package:flutter/material.dart';

import '../models/expense.dart';

class Budget {
  final String? id;
  final String category;
  final double amount;
  final double spent;
  final String period;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  Budget({
    this.id,
    required this.category,
    required this.amount,
    this.spent = 0,
    this.period = 'monthly',
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.updatedAt,
  });

  double get percentage => amount > 0 ? (spent / amount) * 100 : 0;
  double get remaining => amount - spent;
  bool get isExceeded => spent > amount;
  bool get isNearLimit => percentage >= 80 && percentage < 100;
  String get categoryName => _getCategoryName(category);
  IconData get categoryIcon => _getCategoryIcon(category);
  Color get categoryColor => _getCategoryColor(category);

  String get status {
    if (isExceeded) return 'exceeded';
    if (isNearLimit) return 'warning';
    return 'safe';
  }

  String _getCategoryName(String cat) {
    return ExpenseCategory.values
        .firstWhere(
          (e) => e.englishName == cat,
          orElse: () => ExpenseCategory.other,
        )
        .displayName;
  }

  IconData _getCategoryIcon(String cat) {
    return ExpenseCategory.values
        .firstWhere(
          (e) => e.englishName == cat,
          orElse: () => ExpenseCategory.other,
        )
        .icon;
  }

  Color _getCategoryColor(String cat) {
    return ExpenseCategory.values
        .firstWhere(
          (e) => e.englishName == cat,
          orElse: () => ExpenseCategory.other,
        )
        .color;
  }

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['_id'] ?? json['id'],
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      spent: (json['spent'] ?? 0).toDouble(),
      period: json['period'] ?? 'monthly',
      startDate: DateTime.parse(
        json['start_date'] ?? DateTime.now().toIso8601String(),
      ),
      endDate: DateTime.parse(
        json['end_date'] ?? DateTime.now().toIso8601String(),
      ),
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'category': category, 'amount': amount, 'period': period};
  }
}
