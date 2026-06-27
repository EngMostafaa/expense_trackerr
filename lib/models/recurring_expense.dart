// lib/models/recurring_expense.dart

import '../models/expense.dart';

class RecurringExpense {
  final String? id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final String? description;
  final String frequency;
  final int dayOfMonth;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime? lastExecuted;
  final DateTime nextExecution;
  final DateTime createdAt;
  final DateTime updatedAt;

  RecurringExpense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    this.description,
    this.frequency = 'monthly',
    this.dayOfMonth = 1,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.lastExecuted,
    required this.nextExecution,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RecurringExpense.fromJson(Map<String, dynamic> json) {
    return RecurringExpense(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.englishName == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      description: json['description'],
      frequency: json['frequency'] ?? 'monthly',
      dayOfMonth: json['day_of_month'] ?? 1,
      startDate: DateTime.parse(json['start_date']),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : null,
      isActive: json['is_active'] ?? true,
      lastExecuted: json['last_executed'] != null
          ? DateTime.parse(json['last_executed'])
          : null,
      nextExecution: DateTime.parse(json['next_execution']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'category': category.englishName,
      'description': description,
      'frequency': frequency,
      'day_of_month': dayOfMonth,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
    };
  }
}
