// lib/services/voice_service.dart

import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter/material.dart';

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';

  bool get isListening => _isListening;
  String get recognizedText => _recognizedText;

  // ✅ تهيئة الخدمة
  Future<bool> init() async {
    return await _speech.initialize(
      onStatus: (status) {
        print('🔊 Status: $status');
      },
      onError: (error) {
        print('❌ Error: $error');
      },
    );
  }

  // ✅ بدء الاستماع
  void startListening() {
    if (_speech.isAvailable) {
      _isListening = true;
      _speech.listen(
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          print('📝 Recognized: $_recognizedText');
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'ar_EG', // العربية
      );
    }
  }

  // ✅ إيقاف الاستماع
  void stopListening() {
    _isListening = false;
    _speech.stop();
  }

  // ✅ إلغاء الاستماع
  void cancelListening() {
    _isListening = false;
    _speech.cancel();
  }

  // ✅ استخراج المبلغ من النص
  double extractAmount(String text) {
    final RegExp regex = RegExp(r'(\d+\.?\d*)');
    final matches = regex.allMatches(text);
    if (matches.isNotEmpty) {
      final amount = double.tryParse(matches.first.group(0)!);
      return amount ?? 0.0;
    }
    return 0.0;
  }

  // ✅ استخراج الفئة من النص
  String extractCategory(String text) {
    final keywords = {
      'food': ['اكل', 'غذاء', 'مطعم', 'وجبة', 'برجر', 'بيتزا'],
      'transport': ['مواصلات', 'تاكسي', 'أجرة', 'بنزين', 'اوبر'],
      'bills': ['فواتير', 'كهرباء', 'ماء', 'غاز', 'نت'],
      'entertainment': ['ترفيه', 'سينما', 'نادي', 'جيم'],
      'shopping': ['تسوق', 'ملابس', 'أحذية'],
      'health': ['صحة', 'دكتور', 'صيدلية', 'دواء'],
      'education': ['تعليم', 'مدرسة', 'جامعة', 'كورس'],
    };

    String lowerText = text.toLowerCase();
    for (var entry in keywords.entries) {
      for (var keyword in entry.value) {
        if (lowerText.contains(keyword)) {
          return entry.key;
        }
      }
    }
    return 'other';
  }

  // ✅ استخراج العنوان من النص
  String extractTitle(String text) {
    // إزالة الأرقام والمبالغ
    String cleaned = text.replaceAll(RegExp(r'\d+\.?\d*'), '');
    cleaned = cleaned.replaceAll(RegExp(r'جنيه|جنية'), '');
    cleaned = cleaned.replaceAll(RegExp(r'مواصلات|تاكسي|اكل|غذاء'), '');
    cleaned = cleaned.trim();
    return cleaned.isEmpty ? 'مصروف صوتي' : cleaned;
  }

  // ✅ تنظيف النص
  void clear() {
    _recognizedText = '';
  }
}
