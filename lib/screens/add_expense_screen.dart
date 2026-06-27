// lib/screens/add_expense_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../providers/language_provider.dart';
import '../providers/categorization_provider.dart'; // ✅ أضف هذا
import '../l10n/app_translations.dart';
import '../widgets/custom_button.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  ExpenseCategory? _selectedCategory;
  DateTime? _selectedDate;
  bool _isRecurring = false;
  bool _isLoading = false;

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _titleController.text = widget.expense!.title;
      _amountController.text = widget.expense!.amount.toString();
      _selectedCategory = widget.expense!.category;
      _selectedDate = widget.expense!.date;
      _isRecurring = widget.expense!.isRecurring;
      if (widget.expense!.description != null) {
        _descriptionController.text = widget.expense!.description!;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.saveAndValidate()) return;

    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final expense = Expense(
      id: widget.expense?.id,
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _selectedCategory!,
      date: _selectedDate ?? DateTime.now(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      isRecurring: _isRecurring,
    );

    setState(() => _isLoading = true);

    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    bool success;
    if (widget.expense != null) {
      success = await expenseProvider.updateExpense(expense);
    } else {
      success = await expenseProvider.addExpense(expense);
    }

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context, true);
      Helpers.showSnackBar(
        context,
        widget.expense != null
            ? AppTranslations.translate('expense_updated', lang)
            : AppTranslations.translate('expense_added', lang),
      );
    } else {
      Navigator.pop(context, false);
      Helpers.showSnackBar(
        context,
        widget.expense != null
            ? AppTranslations.translate('expense_update_error', lang)
            : AppTranslations.translate('expense_add_error', lang),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final categorizationProvider = Provider.of<CategorizationProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? AppTranslations.translate('edit_expense', lang)
              : AppTranslations.translate('add_expense', lang),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // عنوان المصروف
                Text(
                  '${AppTranslations.translate('title', lang)} *',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                FormBuilderTextField(
                  name: 'title',
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate('enter_title', lang),
                    prefixIcon: const Icon(Icons.title),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    if (value != null && value.length > 2) {
                      categorizationProvider.categorize(value);
                    } else {
                      categorizationProvider.clear();
                    }
                  },
                  validator: FormBuilderValidators.required(
                    errorText: AppTranslations.translate(
                      'please_enter_title',
                      lang,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // ✅ اقتراح الفئة الذكي
                if (categorizationProvider.suggestedCategory != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${AppTranslations.translate('suggestion', lang)}: ${AppTranslations.translate(categorizationProvider.suggestedCategory!, lang)}',
                          style: const TextStyle(color: Colors.green),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${categorizationProvider.confidence.toStringAsFixed(0)}%)',
                          style: TextStyle(
                            color: Colors.green.shade600,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            final category = ExpenseCategory.values.firstWhere(
                              (e) =>
                                  e.englishName ==
                                  categorizationProvider.suggestedCategory,
                              orElse: () => ExpenseCategory.other,
                            );
                            setState(() {
                              _selectedCategory = category;
                            });
                            categorizationProvider.clear();
                          },
                          child: Text(
                            AppTranslations.translate('apply', lang),
                            style: const TextStyle(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),

                // المبلغ
                Text(
                  '${AppTranslations.translate('amount', lang)} *',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                FormBuilderTextField(
                  name: 'amount',
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate('enter_amount', lang),
                    prefixIcon: const Icon(Icons.money),
                    suffixText: 'ج.م',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(
                      errorText: AppTranslations.translate(
                        'please_enter_amount',
                        lang,
                      ),
                    ),
                    FormBuilderValidators.numeric(
                      errorText: AppTranslations.translate(
                        'please_enter_valid_number',
                        lang,
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // الفئة
                Text(
                  '${AppTranslations.translate('category', lang)} *',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ExpenseCategory.values.map((category) {
                      final isSelected = _selectedCategory == category;
                      return ChoiceChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              category.icon,
                              size: 16,
                              color: isSelected ? Colors.white : category.color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppTranslations.translate(
                                category.englishName,
                                lang,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected ? category : null;
                          });
                        },
                        backgroundColor: Colors.white,
                        selectedColor: category.color,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                if (_selectedCategory == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      AppTranslations.translate('please_select_category', lang),
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // التاريخ
                Text(
                  AppTranslations.translate('date', lang),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      locale: const Locale('ar', 'EG'),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.grey),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate != null
                              ? Helpers.formatDate(_selectedDate!)
                              : AppTranslations.translate('select_date', lang),
                          style: TextStyle(
                            color: _selectedDate != null
                                ? Colors.black87
                                : Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // مصروف متكرر
                Row(
                  children: [
                    Switch(
                      value: _isRecurring,
                      onChanged: (value) {
                        setState(() {
                          _isRecurring = value;
                        });
                      },
                      activeColor: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppTranslations.translate('recurring', lang),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // الوصف (اختياري)
                Text(
                  '${AppTranslations.translate('description', lang)} (${AppTranslations.translate('optional', lang)})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                FormBuilderTextField(
                  name: 'description',
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: AppTranslations.translate(
                      'enter_description',
                      lang,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // زر الحفظ
                CustomButton(
                  text: isEditing
                      ? AppTranslations.translate('save', lang)
                      : AppTranslations.translate('add', lang),
                  onPressed: _saveExpense,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
