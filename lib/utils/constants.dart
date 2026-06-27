// lib/utils/constants.dart

import 'package:flutter/material.dart';

class AppConstants {
  // API URLs
  static const String baseUrl = 'http://localhost:8000';
  //static const String baseUrl = 'http://20.20.20.102:8000';
  static const String apiUrl = baseUrl;

  // Auth Endpoints
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String meEndpoint = '/auth/me';

  // Expense Endpoints
  static const String expensesEndpoint = '/expenses/';

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Default Values
  static const double defaultMonthlyIncome = 0.0;
  static const int defaultExpenseLimit = 50;
}

class AppColors {
  static const primary = Color(0xFF4A6CF7);
  static const secondary = Color(0xFF6C5CE7);
  static const background = Color(0xFFF8F9FE);
  static const cardBackground = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF1A1A2E);
  static const textLight = Color(0xFF6B7280);
  static const success = Color(0xFF22C55E);
  static const danger = Color(0xFFEF4444);
  static const warning = Color(0xFFF59E0B);
  static const gradientStart = Color(0xFF4A6CF7);
  static const gradientEnd = Color(0xFF6C5CE7);

  // Category Colors
  static const food = Color(0xFFFF6B6B);
  static const transport = Color(0xFF4ECDC4);
  static const bills = Color(0xFF45B7D1);
  static const entertainment = Color(0xFF96CEB4);
  static const shopping = Color(0xFFFFEAA7);
  static const health = Color(0xFFDDA0DD);
  static const education = Color(0xFF98D8C8);
  static const other = Color(0xFFA8A8A8);
}
