// lib/providers/prediction_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PredictionProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  Map<String, dynamic>? _predictions;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get predictions => _predictions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPredictions() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final data = await _apiService.getPredictions();
      _predictions = data;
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
