// lib/providers/categorization_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CategorizationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  String? _suggestedCategory;
  double _confidence = 0.0;
  bool _isLoading = false;
  String? _error;

  String? get suggestedCategory => _suggestedCategory;
  double get confidence => _confidence;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> categorize(String text) async {
    if (text.trim().isEmpty) {
      _suggestedCategory = null;
      _confidence = 0.0;
      notifyListeners();
      return;
    }

    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _apiService.categorizeText(text);
      _suggestedCategory = result['category'];
      _confidence = (result['confidence'] ?? 0.0) * 100;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _suggestedCategory = null;
    _confidence = 0.0;
    _error = null;
    notifyListeners();
  }
}
