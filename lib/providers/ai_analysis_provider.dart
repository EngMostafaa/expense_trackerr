// lib/providers/ai_analysis_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AIAnalysisProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _analysisData;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get analysisData => _analysisData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> analyzeExpenses() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.analyzeExpenses();
      _analysisData = data;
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
