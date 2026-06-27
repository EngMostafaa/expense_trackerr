// lib/providers/profile_provider.dart

import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  // ✅ إضافة متغيرات المصاريف
  double _totalExpenses = 0.0;
  int _expenseCount = 0;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ✅ Getters للمصاريف
  double get totalExpenses => _totalExpenses;
  int get expenseCount => _expenseCount;

  // جلب بيانات المستخدم
  Future<void> loadUser() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getCurrentUser();
      _user = User.fromJson(data);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ تحديث بيانات المصاريف من ExpenseProvider
  void updateExpenses(double total, int count) {
    _totalExpenses = total;
    _expenseCount = count;
    notifyListeners();
  }

  // ✅ تحديث بيانات المستخدم
  Future<bool> updateUser({
    String? username,
    String? fullName,
    double? monthlyIncome,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _apiService.updateUser(
        username: username,
        fullName: fullName,
        monthlyIncome: monthlyIncome,
      );

      if (response['user'] != null) {
        _user = User.fromJson(response['user']);
      }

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
