// lib/models/expense.dart

import 'package:flutter/material.dart';

enum ExpenseCategory {
  food,
  transport,
  bills,
  entertainment,
  shopping,
  health,
  education,
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.food:
        return 'أكل';
      case ExpenseCategory.transport:
        return 'مواصلات';
      case ExpenseCategory.bills:
        return 'فواتير';
      case ExpenseCategory.entertainment:
        return 'ترفيه';
      case ExpenseCategory.shopping:
        return 'تسوق';
      case ExpenseCategory.health:
        return 'صحة';
      case ExpenseCategory.education:
        return 'تعليم';
      case ExpenseCategory.other:
        return 'أخرى';
    }
  }

  String get englishName {
    return toString().split('.').last;
  }

  IconData get icon {
    switch (this) {
      case ExpenseCategory.food:
        return Icons.fastfood;
      case ExpenseCategory.transport:
        return Icons.directions_car;
      case ExpenseCategory.bills:
        return Icons.receipt_long;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.shopping:
        return Icons.shopping_bag;
      case ExpenseCategory.health:
        return Icons.health_and_safety;
      case ExpenseCategory.education:
        return Icons.school;
      case ExpenseCategory.other:
        return Icons.more_horiz;
    }
  }

  Color get color {
    switch (this) {
      case ExpenseCategory.food:
        return const Color(0xFFFF6B6B);
      case ExpenseCategory.transport:
        return const Color(0xFF4ECDC4);
      case ExpenseCategory.bills:
        return const Color(0xFF45B7D1);
      case ExpenseCategory.entertainment:
        return const Color(0xFF96CEB4);
      case ExpenseCategory.shopping:
        return const Color(0xFFFFEAA7);
      case ExpenseCategory.health:
        return const Color(0xFFDDA0DD);
      case ExpenseCategory.education:
        return const Color(0xFF98D8C8);
      case ExpenseCategory.other:
        return const Color(0xFFA8A8A8);
    }
  }
}

class Expense {
  final String? id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? description;
  final String? receiptImage;
  final String? location;
  final bool isRecurring;

  // ✅ نضيف الحقول الجديدة
  final DateTime createdAt;
  final DateTime updatedAt;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.description,
    this.receiptImage,
    this.location,
    this.isRecurring = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : // ✅ تعيين القيم الافتراضية
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.englishName == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      description: json['description'],
      receiptImage: json['receipt_image'],
      location: json['location'],
      isRecurring: json['is_recurring'] ?? false,
      // ✅ جلب التواريخ من الـ JSON
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'category': category.englishName,
      'date': date.toIso8601String(),
      'description': description,
      'receipt_image': receiptImage,
      'location': location,
      'is_recurring': isRecurring,
      // ✅ إضافة التواريخ في الـ JSON
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? description,
    String? receiptImage,
    String? location,
    bool? isRecurring,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      receiptImage: receiptImage ?? this.receiptImage,
      location: location ?? this.location,
      isRecurring: isRecurring ?? this.isRecurring,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
