// lib/screens/budget_screen.dart

import 'package:expense_tracker/models/budget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../providers/language_provider.dart'; // ✅ أضف هذا
import '../l10n/app_translations.dart'; // ✅ أضف هذا
import '../models/expense.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    await budgetProvider.loadBudgets();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddBudgetDialog() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final selectedCategory = await showDialog<ExpenseCategory>(
      context: context,
      builder: (context) => _CategoryPickerDialog(lang: lang),
    );

    if (selectedCategory == null) return;

    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${AppTranslations.translate('set_budget', lang)} - ${AppTranslations.translate(selectedCategory.englishName, lang)}',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppTranslations.translate('budget_amount', lang),
                  suffixText: 'ج.م',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppTranslations.translate(
                      'please_enter_amount',
                      lang,
                    );
                  }
                  if (double.tryParse(value) == null) {
                    return AppTranslations.translate(
                      'please_enter_valid_number',
                      lang,
                    );
                  }
                  return null;
                },
              ),
            ],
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

    if (result == true && amountController.text.isNotEmpty) {
      final budgetProvider = Provider.of<BudgetProvider>(
        context,
        listen: false,
      );
      final success = await budgetProvider.saveBudget(
        selectedCategory.englishName,
        double.parse(amountController.text),
      );

      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_saved', lang),
        );
        _loadData();
      } else {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_save_error', lang),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    if (_isLoading || budgetProvider.isLoading) {
      return Scaffold(
        body: Center(child: Text(AppTranslations.translate('loading', lang))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('budget_title', lang)),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddBudgetDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ملخص الميزانية
              _buildSummaryCard(budgetProvider, lang),
              const SizedBox(height: 24),

              // قائمة الميزانيات
              Text(
                AppTranslations.translate('budget_by_category', lang),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              if (budgetProvider.budgets.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppTranslations.translate('no_budgets', lang),
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          AppTranslations.translate('add_budget', lang),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...budgetProvider.budgets.map(
                  (budget) => _buildBudgetCard(budget, lang),
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BudgetProvider provider, String lang) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppTranslations.translate('budget_summary', lang),
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(
                AppTranslations.translate('total_budget', lang),
                Helpers.formatCurrency(provider.totalBudget),
                Icons.account_balance,
              ),
              _buildSummaryItem(
                AppTranslations.translate('spent', lang),
                Helpers.formatCurrency(provider.totalSpent),
                Icons.receipt_long,
              ),
              _buildSummaryItem(
                AppTranslations.translate('remaining', lang),
                Helpers.formatCurrency(provider.totalRemaining),
                Icons.savings,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: provider.totalPercentage / 100,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${provider.totalPercentage.toStringAsFixed(1)}% ${AppTranslations.translate('used', lang)}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildBudgetCard(Budget budget, String lang) {
    Color progressColor;
    String statusText;
    IconData statusIcon;

    if (budget.isExceeded) {
      progressColor = Colors.red;
      statusText = AppTranslations.translate('exceeded', lang);
      statusIcon = Icons.warning;
    } else if (budget.isNearLimit) {
      progressColor = Colors.orange;
      statusText = AppTranslations.translate('near_limit', lang);
      statusIcon = Icons.warning_amber;
    } else {
      progressColor = Colors.green;
      statusText = AppTranslations.translate('safe', lang);
      statusIcon = Icons.check_circle;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(budget.categoryIcon, color: budget.categoryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppTranslations.translate(budget.category, lang),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(statusIcon, color: progressColor, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${Helpers.formatCurrency(budget.spent)} / ${Helpers.formatCurrency(budget.amount)}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  '${budget.percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: budget.percentage / 100,
                minHeight: 6,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  statusText,
                  style: TextStyle(fontSize: 12, color: progressColor),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () {
                    _showEditBudgetDialog(budget);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditBudgetDialog(Budget budget) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final amountController = TextEditingController(
      text: budget.amount.toString(),
    );
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${AppTranslations.translate('edit_budget', lang)} - ${AppTranslations.translate(budget.category, lang)}',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppTranslations.translate('budget_amount', lang),
                  suffixText: 'ج.م',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppTranslations.translate(
                      'please_enter_amount',
                      lang,
                    );
                  }
                  if (double.tryParse(value) == null) {
                    return AppTranslations.translate(
                      'please_enter_valid_number',
                      lang,
                    );
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: Text(AppTranslations.translate('cancel', lang)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, 'delete');
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppTranslations.translate('delete', lang)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, 'update');
              }
            },
            child: Text(AppTranslations.translate('update', lang)),
          ),
        ],
      ),
    );

    if (result == 'delete') {
      final budgetProvider = Provider.of<BudgetProvider>(
        context,
        listen: false,
      );
      final success = await budgetProvider.deleteBudget(budget.category);

      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_deleted', lang),
        );
        _loadData();
      } else {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_delete_error', lang),
          isError: true,
        );
      }
    } else if (result == 'update' && amountController.text.isNotEmpty) {
      final budgetProvider = Provider.of<BudgetProvider>(
        context,
        listen: false,
      );
      final success = await budgetProvider.saveBudget(
        budget.category,
        double.parse(amountController.text),
      );

      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_updated', lang),
        );
        _loadData();
      } else {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('budget_update_error', lang),
          isError: true,
        );
      }
    }
  }
}

// ========== Category Picker Dialog ==========

class _CategoryPickerDialog extends StatelessWidget {
  final String lang;

  const _CategoryPickerDialog({required this.lang});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppTranslations.translate('select_category', lang)),
      content: SizedBox(
        width: double.maxFinite,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ExpenseCategory.values.map((category) {
            return ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(category.icon, size: 16, color: category.color),
                  const SizedBox(width: 4),
                  Text(AppTranslations.translate(category.englishName, lang)),
                ],
              ),
              selected: false,
              onSelected: (selected) {
                Navigator.pop(context, category);
              },
              backgroundColor: Colors.white,
              selectedColor: category.color.withOpacity(0.2),
            );
          }).toList(),
        ),
      ),
    );
  }
}
