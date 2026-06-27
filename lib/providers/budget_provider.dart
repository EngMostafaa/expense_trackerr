// lib/providers/budget_provider.dart

import 'package:flutter/material.dart';
import '../models/budget.dart';
import '../services/api_service.dart';

class BudgetProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Budget> _budgets = [];
  bool _isLoading = false;
  String? _error;

  List<Budget> get budgets => _budgets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // جلب الميزانيات
  Future<void> loadBudgets() async {
    if (_isLoading) return;

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getBudgetStatus();
      _budgets = (data as List).map((e) => Budget.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إنشاء أو تحديث ميزانية
  Future<bool> saveBudget(String category, double amount) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.createBudget(category, amount);
      await loadBudgets();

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

  // حذف ميزانية
  Future<bool> deleteBudget(String category) async {
    try {
      _isLoading = true;
      notifyListeners();

      print('🗑️ جاري حذف الميزانية: $category'); // ✅ للـ Debug

      await _apiService.deleteBudget(category);
      await loadBudgets();

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ فشل حذف الميزانية: $e'); // ✅ للـ Debug
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // إحصائيات الميزانية
  double get totalBudget => _budgets.fold(0, (sum, b) => sum + b.amount);
  double get totalSpent => _budgets.fold(0, (sum, b) => sum + b.spent);
  double get totalRemaining => totalBudget - totalSpent;
  double get totalPercentage =>
      totalBudget > 0 ? (totalSpent / totalBudget) * 100 : 0;

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
