// lib/screens/voice_expense_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/voice_service.dart';
import '../providers/language_provider.dart';
import '../providers/expense_provider.dart';
import '../l10n/app_translations.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class VoiceExpenseScreen extends StatefulWidget {
  const VoiceExpenseScreen({super.key});

  @override
  State<VoiceExpenseScreen> createState() => _VoiceExpenseScreenState();
}

class _VoiceExpenseScreenState extends State<VoiceExpenseScreen> {
  final VoiceService _voiceService = VoiceService();
  bool _isInitialized = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    final initialized = await _voiceService.init();
    setState(() {
      _isInitialized = initialized;
    });
  }

  void _startListening() {
    if (_isInitialized) {
      _voiceService.startListening();
      setState(() {});
    }
  }

  void _stopListening() {
    _voiceService.stopListening();
    setState(() {});
  }

  void _clearText() {
    _voiceService.clear();
    setState(() {});
  }

  Future<void> _addExpense() async {
    final text = _voiceService.recognizedText;
    if (text.isEmpty) {
      Helpers.showSnackBar(context, 'لا يوجد نص لإضافة المصروف', isError: true);
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    final amount = _voiceService.extractAmount(text);
    final category = _voiceService.extractCategory(text);
    final title = _voiceService.extractTitle(text);

    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    // تحويل الفئة
    final expenseCategory = ExpenseCategory.values.firstWhere(
      (e) => e.englishName == category,
      orElse: () => ExpenseCategory.other,
    );

    final expense = Expense(
      title: title,
      amount: amount > 0 ? amount : 0,
      category: expenseCategory,
      date: DateTime.now(),
      description: text,
    );

    final success = await expenseProvider.addExpense(expense);

    setState(() {
      _isProcessing = false;
    });

    if (success) {
      Helpers.showSnackBar(context, '✅ تم إضافة المصروف بنجاح');
      _voiceService.clear();
      Navigator.pop(context, true);
    } else {
      Helpers.showSnackBar(context, '❌ فشل إضافة المصروف', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;
    final text = _voiceService.recognizedText;
    final amount = _voiceService.extractAmount(text);
    final category = _voiceService.extractCategory(text);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('voice_expense', lang)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // ✅ زر التسجيل
            GestureDetector(
              onTapDown: (_) => _startListening(),
              onTapUp: (_) => _stopListening(),
              onTapCancel: _stopListening,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: _voiceService.isListening
                      ? const LinearGradient(
                          colors: [Colors.red, Colors.redAccent],
                        )
                      : const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_voiceService.isListening
                                  ? Colors.red
                                  : AppColors.primary)
                              .withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _voiceService.isListening ? Icons.mic : Icons.mic_none,
                      size: 48,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _voiceService.isListening
                          ? 'تحدث...'
                          : 'اضغط مع الاستمرار',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    if (_voiceService.isListening) const SizedBox(height: 4),
                    if (_voiceService.isListening)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // ✅ النص المستخرج
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '📝 النص المستخرج',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: _clearText,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text.isEmpty ? 'انتظر النص...' : text,
                    style: TextStyle(
                      fontSize: text.isEmpty ? 14 : 16,
                      color: text.isEmpty ? Colors.grey : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ✅ النتيجة
            if (text.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '📊 النتيجة',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildResultRow(
                      'المبلغ',
                      amount > 0
                          ? Helpers.formatCurrency(amount)
                          : 'لم يتم التعرف',
                      amount > 0 ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 4),
                    _buildResultRow(
                      'الفئة',
                      category != 'other' ? category : 'غير معروفة',
                      category != 'other' ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(height: 4),
                    _buildResultRow(
                      'العنوان',
                      _voiceService.extractTitle(text),
                      Colors.purple,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ✅ زر الإضافة
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _addExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '✅ إضافة المصروف',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],

            const Spacer(),

            // ✅ تعليمات
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'اضغط مع الاستمرار على زر الميكروفون وتحدث',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
