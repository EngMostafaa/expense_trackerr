// lib/utils/helpers.dart

import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../models/expense.dart';

class Helpers {
  // تنسيق المبلغ بالعملة
  static String formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '${formatter.format(amount)} ج.م';
  }

  // تنسيق التاريخ
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'ar').format(date);
  }

  // تنسيق الوقت
  static String formatTime(DateTime date) {
    return DateFormat('hh:mm a', 'en').format(date);
  }

  // الحصول على أيقونة الفئة
  static IconData getCategoryIcon(ExpenseCategory category) {
    return category.icon;
  }

  // الحصول على لون الفئة
  static Color getCategoryColor(ExpenseCategory category) {
    return category.color;
  }

  // الحصول على اسم الفئة
  static String getCategoryName(ExpenseCategory category) {
    return category.displayName;
  }

  // حساب النسبة المئوية
  static double calculatePercentage(double value, double total) {
    if (total == 0) return 0;
    return (value / total) * 100;
  }

  // التحقق من صحة البريد الإلكتروني
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  // عرض SnackBar
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
