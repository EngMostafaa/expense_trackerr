// lib/providers/auth_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  User? _user;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppConstants.tokenKey);

    if (_token != null) {
      _isAuthenticated = true;
      await loadUser();
    }

    notifyListeners();
  }

  Future<void> loadUser() async {
    try {
      _isLoading = true;
      notifyListeners();

      final data = await _apiService.getCurrentUser();
      _user = User.fromJson(data);
      _isAuthenticated = true;

      // حفظ بيانات المستخدم
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, data.toString());
    } catch (e) {
      _isAuthenticated = false;
      _token = null;
      _user = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userKey);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final data = await _apiService.login(email: email, password: password);

      _token = data['token'];
      _user = User.fromJson(data['user']);
      _isAuthenticated = true;

      // حفظ بيانات المستخدم
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, data['user'].toString());

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
    double monthlyIncome = 0,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _apiService.register(
        username: username,
        email: email,
        password: password,
        fullName: fullName,
        monthlyIncome: monthlyIncome,
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    _token = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  void updateUser(User newUser) {
    _user = newUser;
    notifyListeners();
  }
}
