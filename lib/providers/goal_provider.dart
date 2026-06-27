// lib/providers/goal_provider.dart

import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/api_service.dart';

class GoalProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Goal> _goals = [];
  bool _isLoading = false;
  String? _error;

  List<Goal> get goals => _goals;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadGoals() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getGoals();
      _goals = data.map((e) => Goal.fromJson(e)).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addGoal(Goal goal) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.createGoal(goal.toJson());
      await loadGoals();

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

  Future<bool> deleteGoal(String id) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.deleteGoal(id);
      await loadGoals();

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

  Future<bool> addSavings(String id, double amount) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.addGoalSavings(id, amount);
      await loadGoals();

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
