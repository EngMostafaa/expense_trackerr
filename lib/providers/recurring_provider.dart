// lib/providers/recurring_provider.dart

import 'package:flutter/material.dart';
import '../models/recurring_expense.dart';
import '../services/api_service.dart';

class RecurringProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<RecurringExpense> _recurringExpenses = [];
  bool _isLoading = false;
  String? _error;

  List<RecurringExpense> get recurringExpenses => _recurringExpenses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRecurringExpenses() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getRecurringExpenses();
      _recurringExpenses = data
          .map((e) => RecurringExpense.fromJson(e))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addRecurringExpense(RecurringExpense expense) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.createRecurringExpense(expense.toJson());
      await loadRecurringExpenses();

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

  Future<bool> deleteRecurringExpense(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.deleteRecurringExpense(id);
      await loadRecurringExpenses();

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

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
