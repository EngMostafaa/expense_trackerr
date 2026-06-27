// lib/screens/recurring_expenses_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recurring_provider.dart';
import '../providers/language_provider.dart';
import '../models/expense.dart';
import '../models/recurring_expense.dart';
import '../l10n/app_translations.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class RecurringExpensesScreen extends StatefulWidget {
  const RecurringExpensesScreen({super.key});

  @override
  State<RecurringExpensesScreen> createState() =>
      _RecurringExpensesScreenState();
}

class _RecurringExpensesScreenState extends State<RecurringExpensesScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<RecurringProvider>(context, listen: false);
    await provider.loadRecurringExpenses();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddDialog() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    ExpenseCategory? selectedCategory;
    String frequency = 'monthly';
    int dayOfMonth = 1;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('add_recurring', lang)),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // العنوان
                  TextFormField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('title', lang),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_title',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  // المبلغ
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('amount', lang),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return AppTranslations.translate(
                          'please_enter_amount',
                          lang,
                        );
                      }
                      if (double.tryParse(v) == null) {
                        return AppTranslations.translate(
                          'please_enter_valid_number',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  // الفئة
                  DropdownButtonFormField<ExpenseCategory>(
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('category', lang),
                      border: const OutlineInputBorder(),
                    ),
                    value: selectedCategory,
                    items: ExpenseCategory.values.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(
                          AppTranslations.translate(cat.englishName, lang),
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => selectedCategory = v,
                    validator: (v) {
                      if (v == null) {
                        return AppTranslations.translate(
                          'please_select_category',
                          lang,
                        );
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  // التكرار
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('frequency', lang),
                      border: const OutlineInputBorder(),
                    ),
                    value: frequency,
                    items: [
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text(AppTranslations.translate('monthly', lang)),
                      ),
                      DropdownMenuItem(
                        value: 'weekly',
                        child: Text(AppTranslations.translate('weekly', lang)),
                      ),
                      DropdownMenuItem(
                        value: 'yearly',
                        child: Text(AppTranslations.translate('yearly', lang)),
                      ),
                    ],
                    onChanged: (v) => frequency = v!,
                  ),
                  const SizedBox(height: 8),
                  // يوم التنفيذ
                  TextFormField(
                    initialValue: '1',
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate(
                        'day_of_month',
                        lang,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => dayOfMonth = int.tryParse(v) ?? 1,
                  ),
                  const SizedBox(height: 8),
                  // الوصف
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('description', lang),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppTranslations.translate('cancel', lang)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: Text(AppTranslations.translate('save', lang)),
          ),
        ],
      ),
    );

    if (result == true && selectedCategory != null) {
      final expense = RecurringExpense(
        title: titleController.text.trim(),
        amount: double.parse(amountController.text.trim()),
        category: selectedCategory!,
        description: descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
        frequency: frequency,
        dayOfMonth: dayOfMonth,
        startDate: DateTime.now(),
        nextExecution: DateTime.now().add(const Duration(days: 30)),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = Provider.of<RecurringProvider>(context, listen: false);
      final success = await provider.addRecurringExpense(expense);
      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('recurring_added', lang),
        );
        _loadData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecurringProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('recurring_expenses', lang)),
        backgroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showAddDialog),
        ],
      ),
      body: _isLoading || provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.recurringExpenses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.repeat, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(AppTranslations.translate('no_recurring', lang)),
                  const SizedBox(height: 8),
                  Text(
                    AppTranslations.translate('add_recurring_hint', lang),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.recurringExpenses.length,
              itemBuilder: (context, index) {
                final expense = provider.recurringExpenses[index];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      expense.category.icon,
                      color: expense.category.color,
                    ),
                    title: Text(expense.title),
                    subtitle: Text(
                      '${AppTranslations.translate(expense.category.englishName, lang)} • ${AppTranslations.translate(expense.frequency, lang)} • ${AppTranslations.translate('day_of_month', lang)} ${expense.dayOfMonth}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Helpers.formatCurrency(expense.amount),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                            size: 20,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: Text(
                                  AppTranslations.translate(
                                    'confirm_delete',
                                    lang,
                                  ),
                                ),
                                content: Text(
                                  '${AppTranslations.translate('sure_delete', lang)} "${expense.title}"؟',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: Text(
                                      AppTranslations.translate('cancel', lang),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                    child: Text(
                                      AppTranslations.translate('delete', lang),
                                    ),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              final success = await provider
                                  .deleteRecurringExpense(expense.id!);
                              if (success) {
                                Helpers.showSnackBar(
                                  context,
                                  AppTranslations.translate(
                                    'recurring_deleted',
                                    lang,
                                  ),
                                );
                                _loadData();
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
