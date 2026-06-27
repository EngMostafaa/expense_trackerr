// lib/providers/language_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'language_code';

  Locale _locale = const Locale('ar', 'EG');

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isArabic => _locale.languageCode == 'ar';

  LanguageProvider() {
    _loadLanguage();
  }

  // تحميل اللغة من التخزين المحلي
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_languageKey) ?? 'ar';
    _locale = code == 'ar'
        ? const Locale('ar', 'EG')
        : const Locale('en', 'US');
    notifyListeners();
  }

  // تبديل اللغة
  Future<void> toggleLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final isArabic = _locale.languageCode == 'ar';
    _locale = isArabic ? const Locale('en', 'US') : const Locale('ar', 'EG');
    await prefs.setString(_languageKey, _locale.languageCode);
    notifyListeners();
  }

  // تعيين اللغة
  Future<void> setLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    _locale = code == 'ar'
        ? const Locale('ar', 'EG')
        : const Locale('en', 'US');
    await prefs.setString(_languageKey, code);
    notifyListeners();
  }
}
