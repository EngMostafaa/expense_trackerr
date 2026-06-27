// lib/providers/expense_provider.dart

import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/api_service.dart';
import '../utils/constants.dart'; // ✅ أضف هذا الاستيراد

class ExpenseProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  Map<String, dynamic>? _dashboardData;
  String? _error;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  String? get error => _error;

  // جلب المصاريف
  Future<void> loadExpenses({
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // منع التحميل المتكرر
    if (_isLoading) return;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getExpenses(
        category: category,
        startDate: startDate,
        endDate: endDate,
        limit: AppConstants.defaultExpenseLimit, // ✅ إضافة الـ Limit
      );

      _expenses = data.map((e) => Expense.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // جلب بيانات لوحة التحكم
  Future<void> loadDashboard() async {
    // منع التحميل المتكرر
    if (_isLoading) return;

    try {
      final data = await _apiService.getDashboardSummary();
      _dashboardData = data;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  // إضافة مصروف
  Future<bool> addExpense(Expense expense) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.createExpense(expense.toJson());

      // تحديث القائمة
      await loadExpenses();
      await loadDashboard();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // تحديث مصروف
  Future<bool> updateExpense(Expense expense) async {
    if (expense.id == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.updateExpense(expense.id!, expense.toJson());
      await loadExpenses();
      await loadDashboard();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // حذف مصروف
  Future<bool> deleteExpense(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.deleteExpense(id);
      await loadExpenses();
      await loadDashboard();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // حساب إجمالي المصاريف
  double get totalExpenses {
    return _expenses.fold(0, (sum, e) => sum + e.amount);
  }

  // المصاريف حسب الفئة
  Map<String, double> get expensesByCategory {
    final map = <String, double>{};
    for (final expense in _expenses) {
      final category = expense.category.displayName;
      map[category] = (map[category] ?? 0) + expense.amount;
    }
    return map;
  }

  // أعلى فئة
  String? get topCategory {
    final map = expensesByCategory;
    if (map.isEmpty) return null;
    return map.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  // متوسط المصاريف اليومي
  double get averageDailyExpense {
    if (_expenses.isEmpty) return 0;
    final days = DateTime.now().difference(_expenses.first.date).inDays + 1;
    return totalExpenses / (days > 0 ? days : 1);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
