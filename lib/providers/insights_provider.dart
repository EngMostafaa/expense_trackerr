// lib/providers/insights_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class InsightsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _insights;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get insights => _insights;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadInsights() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getInsights();
      _insights = data;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
