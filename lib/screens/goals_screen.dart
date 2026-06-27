// lib/screens/goals_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goal_provider.dart';
import '../providers/language_provider.dart';
import '../models/goal.dart';
import '../l10n/app_translations.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<GoalProvider>(context, listen: false);
    await provider.loadGoals();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showAddGoalDialog() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    DateTime? targetDate;
    String selectedIcon = '🎯';

    final icons = ['🎯', '🚗', '✈️', '🏠', '💻', '📱', '💍', '🎓', '🏖️', '🎮'];

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('add_goal', lang)),
        content: SizedBox(
          width: double.maxFinite,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // الأيقونة
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: icons.map((icon) {
                      return ChoiceChip(
                        label: Text(icon, style: const TextStyle(fontSize: 24)),
                        selected: selectedIcon == icon,
                        onSelected: (selected) {
                          setState(() {
                            selectedIcon = icon;
                          });
                        },
                        selectedColor: AppColors.primary,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  // العنوان
                  TextFormField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: AppTranslations.translate('goal_title', lang),
                      hintText: AppTranslations.translate(
                        'enter_goal_title',
                        lang,
                      ),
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
                      labelText: AppTranslations.translate(
                        'target_amount',
                        lang,
                      ),
                      hintText: AppTranslations.translate(
                        'enter_target_amount',
                        lang,
                      ),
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
                  // التاريخ المستهدف
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(
                          const Duration(days: 30),
                        ),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 10),
                        ),
                      );
                      if (date != null) {
                        setState(() {
                          targetDate = date;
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
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.grey),
                          const SizedBox(width: 12),
                          Text(
                            targetDate != null
                                ? Helpers.formatDate(targetDate!)
                                : AppTranslations.translate(
                                    'select_target_date',
                                    lang,
                                  ),
                            style: TextStyle(
                              color: targetDate != null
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
              if (formKey.currentState!.validate() && targetDate != null) {
                Navigator.pop(context, true);
              }
            },
            child: Text(AppTranslations.translate('save', lang)),
          ),
        ],
      ),
    );

    if (result == true && targetDate != null) {
      final goal = Goal(
        title: titleController.text.trim(),
        targetAmount: double.parse(amountController.text.trim()),
        targetDate: targetDate!,
        icon: selectedIcon,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final provider = Provider.of<GoalProvider>(context, listen: false);
      final success = await provider.addGoal(goal);
      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('goal_added', lang),
        );
        _loadData();
      }
    }
  }

  Future<void> _showAddSavingsDialog(Goal goal) async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('add_savings', lang)),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppTranslations.translate(
                'enter_savings_amount',
                lang,
              ),
              border: const OutlineInputBorder(),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) {
                return AppTranslations.translate('please_enter_amount', lang);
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

    if (result == true && controller.text.isNotEmpty) {
      final provider = Provider.of<GoalProvider>(context, listen: false);
      final success = await provider.addSavings(
        goal.id!,
        double.parse(controller.text.trim()),
      );
      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('savings_added', lang),
        );
        _loadData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<GoalProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('goals', lang)),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddGoalDialog,
          ),
        ],
      ),
      body: _isLoading || provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.goals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flag, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    AppTranslations.translate('no_goals', lang),
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppTranslations.translate('add_goal_hint', lang),
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.goals.length,
              itemBuilder: (context, index) {
                final goal = provider.goals[index];
                return _buildGoalCard(goal, lang);
              },
            ),
    );
  }

  Widget _buildGoalCard(Goal goal, String lang) {
    final progress = goal.percentage.clamp(0, 100);
    final color = progress >= 80
        ? Colors.green
        : progress >= 50
        ? Colors.orange
        : Colors.blue;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(goal.icon, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${Helpers.formatCurrency(goal.savedAmount)} / ${Helpers.formatCurrency(goal.targetAmount)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: Text(
                          AppTranslations.translate('confirm_delete', lang),
                        ),
                        content: Text(
                          '${AppTranslations.translate('sure_delete', lang)} "${goal.title}"؟',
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
                      final provider = Provider.of<GoalProvider>(
                        context,
                        listen: false,
                      );
                      final success = await provider.deleteGoal(goal.id!);
                      if (success) {
                        Helpers.showSnackBar(
                          context,
                          AppTranslations.translate('goal_deleted', lang),
                        );
                        _loadData();
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${AppTranslations.translate('progress', lang)}: ${progress.toStringAsFixed(0)}%',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  '${AppTranslations.translate('remaining_time', lang)}: ${goal.remainingDays > 0 ? AppTranslations.translateWithParams('remaining_months', lang, {'months': (goal.remainingDays / 30).ceil().toString()}) : 'انتهى'}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress / 100,
                minHeight: 8,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            const SizedBox(height: 8),
            if (goal.suggestedMonthlySaving > 0)
              Text(
                '${AppTranslations.translate('suggested_saving', lang)}: ${Helpers.formatCurrency(goal.suggestedMonthlySaving)}/شهر',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showAddSavingsDialog(goal),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  '+ ${AppTranslations.translate('add_savings', lang)}',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
