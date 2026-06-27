// lib/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  final Dio _dio = Dio();

  ApiService() {
    _dio.options.baseUrl = AppConstants.apiUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);
    _dio.options.headers['Content-Type'] = 'application/json';
    _dio.options.headers['Accept'] = 'application/json';

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString(AppConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.remove(AppConstants.tokenKey);
            await prefs.remove(AppConstants.userKey);
          }
          return handler.next(error);
        },
      ),
    );
  }

  // ========== Auth APIs ==========

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
    double monthlyIncome = 0,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.registerEndpoint,
        data: {
          'username': username,
          'email': email,
          'password': password,
          'full_name': fullName,
          'monthly_income': monthlyIncome,
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );

      if (response.data['token'] != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, response.data['token']);
      }

      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _dio.get(AppConstants.meEndpoint);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(AppConstants.userKey);
  }

  // ========== Expense APIs ==========

  Future<Map<String, dynamic>> createExpense(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        AppConstants.expensesEndpoint,
        data: data,
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<dynamic>> getExpenses({
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 100,
    int skip = 0,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null) queryParams['category'] = category;
      if (startDate != null)
        queryParams['start_date'] = startDate.toIso8601String();
      if (endDate != null) queryParams['end_date'] = endDate.toIso8601String();
      queryParams['limit'] = limit;
      queryParams['skip'] = skip;

      final response = await _dio.get(
        AppConstants.expensesEndpoint,
        queryParameters: queryParams,
      );
      return response.data['expenses'] ?? [];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getExpenseById(String id) async {
    try {
      final response = await _dio.get('${AppConstants.expensesEndpoint}$id');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateExpense(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.put(
        '${AppConstants.expensesEndpoint}$id',
        data: data,
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ✅ دالة حذف المصروف (كانت ناقصة)
  Future<Map<String, dynamic>> deleteExpense(String id) async {
    try {
      final response = await _dio.delete('${AppConstants.expensesEndpoint}$id');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getDashboardSummary() async {
    try {
      final response = await _dio.get(
        '${AppConstants.expensesEndpoint}summary/dashboard',
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========== Budget APIs ==========

  Future<List<dynamic>> getBudgetStatus() async {
    try {
      final response = await _dio.get('/budget/status');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createBudget(
    String category,
    double amount,
  ) async {
    try {
      final response = await _dio.post(
        '/budget/',
        data: {'category': category, 'amount': amount, 'period': 'monthly'},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ✅ دالة حذف الميزانية (مرة واحدة فقط)
  Future<Map<String, dynamic>> deleteBudget(String category) async {
    try {
      final response = await _dio.delete('/budget/$category');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ✅ أضف هذه الدالة بعد دالة getCurrentUser
  Future<Map<String, dynamic>> updateUser({
    String? username,
    String? fullName,
    double? monthlyIncome,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (username != null) data['username'] = username;
      if (fullName != null) data['full_name'] = fullName;
      if (monthlyIncome != null) data['monthly_income'] = monthlyIncome;

      final response = await _dio.put('/auth/profile', data: data);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }
  // ========== AI Analysis APIs ==========

  Future<Map<String, dynamic>> analyzeExpenses() async {
    try {
      final response = await _dio.get('/analysis/expenses');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getPredictions() async {
    try {
      final response = await _dio.get('/analysis/predictions');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ========== Recurring APIs ==========

  Future<List<dynamic>> getRecurringExpenses() async {
    try {
      final response = await _dio.get('/recurring/');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createRecurringExpense(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post('/recurring/', data: data);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteRecurringExpense(String id) async {
    try {
      final response = await _dio.delete('/recurring/$id');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> categorizeText(String text) async {
    try {
      final response = await _dio.post(
        '/analysis/categorize',
        data: {'text': text},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }
  // ========== Goals APIs ==========

  Future<List<dynamic>> getGoals() async {
    try {
      final response = await _dio.get('/goals/');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> createGoal(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/goals/', data: data);
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> deleteGoal(String id) async {
    try {
      final response = await _dio.delete('/goals/$id');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> addGoalSavings(String id, double amount) async {
    try {
      final response = await _dio.post(
        '/goals/$id/savings',
        data: {'amount': amount},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getRecommendations() async {
    try {
      final response = await _dio.get('/analysis/recommendations');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> chat(String message) async {
    try {
      final response = await _dio.post(
        '/analysis/chat',
        data: {'message': message},
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getInsights() async {
    try {
      final response = await _dio.get('/analysis/insights');
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }
  // ========== Error Handler ==========

  dynamic _handleError(dynamic error) {
    if (error is DioException) {
      final response = error.response;
      if (response != null && response.data != null) {
        final message = response.data['detail'] ?? 'حدث خطأ';
        return Exception(message);
      }
      return Exception('خطأ في الاتصال بالخادم');
    }
    return Exception('حدث خطأ غير متوقع');
  }
}
