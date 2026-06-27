// lib/providers/chat_provider.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, String>> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ✅ إضافة رسالة المستخدم
  void addUserMessage(String message) {
    _messages.add({'role': 'user', 'content': message});
    notifyListeners();
  }

  // ✅ إضافة رد البوت
  void addBotMessage(String message) {
    _messages.add({'role': 'bot', 'content': message});
    notifyListeners();
  }

  // ✅ إرسال رسالة ومعالجة الرد
  Future<void> sendMessage(String message) async {
    if (message.trim().isEmpty) return;

    try {
      _isLoading = true;
      _error = null;

      // إضافة رسالة المستخدم
      addUserMessage(message);

      // إرسال للـ API
      final response = await _apiService.chat(message);

      // إضافة رد البوت
      addBotMessage(response['response'] ?? 'عذراً، لم أفهم سؤالك');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      addBotMessage('❌ عذراً، حدث خطأ. حاول مرة أخرى');
    }
  }

  // ✅ مسح المحادثة
  void clearChat() {
    _messages.clear();
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
