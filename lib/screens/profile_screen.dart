// lib/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/app_translations.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    await Future.wait([
      profileProvider.loadUser(),
      expenseProvider.loadExpenses(),
    ]);

    // ✅ تحديث المصاريف في ProfileProvider
    profileProvider.updateExpenses(
      expenseProvider.totalExpenses,
      expenseProvider.expenses.length,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('logout', _getLanguageCode())),
        content: Text(
          AppTranslations.translate('sure_delete', _getLanguageCode()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppTranslations.translate('cancel', _getLanguageCode()),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(
              AppTranslations.translate('logout', _getLanguageCode()),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  String _getLanguageCode() {
    return Provider.of<LanguageProvider>(context, listen: false).languageCode;
  }

  Future<void> _showEditProfileDialog() async {
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    final user = profileProvider.user;
    final languageCode = _getLanguageCode();

    if (user == null) return;

    final nameController = TextEditingController(text: user.fullName ?? '');
    final usernameController = TextEditingController(text: user.username);
    final incomeController = TextEditingController(
      text: user.monthlyIncome.toString(),
    );
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('edit_profile', languageCode)),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: AppTranslations.translate(
                    'full_name',
                    languageCode,
                  ),
                  prefixIcon: const Icon(Icons.person),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppTranslations.translate('error', languageCode);
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: usernameController,
                decoration: InputDecoration(
                  labelText: AppTranslations.translate(
                    'username',
                    languageCode,
                  ),
                  prefixIcon: const Icon(Icons.person_outline),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppTranslations.translate('error', languageCode);
                  }
                  if (value.length < 3) {
                    return AppTranslations.translate('error', languageCode);
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: incomeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppTranslations.translate(
                    'monthly_income',
                    languageCode,
                  ),
                  prefixIcon: const Icon(Icons.money),
                  suffixText: 'ج.م',
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppTranslations.translate('error', languageCode);
                  }
                  if (double.tryParse(value) == null) {
                    return AppTranslations.translate('error', languageCode);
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
            child: Text(AppTranslations.translate('cancel', languageCode)),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: Text(AppTranslations.translate('save', languageCode)),
          ),
        ],
      ),
    );

    if (result == true) {
      final success = await profileProvider.updateUser(
        username: usernameController.text.trim(),
        fullName: nameController.text.trim(),
        monthlyIncome: double.parse(incomeController.text.trim()),
      );

      if (success) {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('success', _getLanguageCode()),
        );
        _loadData();
      } else {
        Helpers.showSnackBar(
          context,
          AppTranslations.translate('error', _getLanguageCode()),
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = Provider.of<ProfileProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    if (_isLoading || profileProvider.isLoading) {
      return Scaffold(
        body: Center(child: Text(AppTranslations.translate('loading', lang))),
      );
    }

    final user = profileProvider.user;
    if (user == null) {
      return Scaffold(
        body: Center(child: Text(AppTranslations.translate('no_data', lang))),
      );
    }

    // ✅ استخدام totalExpenses من ProfileProvider
    final totalExpenses = profileProvider.totalExpenses;
    final expenseCount = profileProvider.expenseCount;
    final averageExpense = expenseCount > 0
        ? (totalExpenses / expenseCount).toDouble()
        : 0.0;
    final savings = user.monthlyIncome - totalExpenses;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('profile_title', lang)),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _showEditProfileDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بطاقة المستخدم
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Text(
                      user.fullName?.isNotEmpty == true
                          ? user.fullName![0].toUpperCase()
                          : user.username[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.fullName ?? user.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '@${user.username}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // إحصائيات
            Text(
              AppTranslations.translate('my_stats', lang),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildStatRow(
                    AppTranslations.translate('expense_count', lang),
                    expenseCount.toString(),
                    Icons.receipt_long,
                    Colors.blue,
                  ),
                  const Divider(height: 16),
                  _buildStatRow(
                    AppTranslations.translate('total_expenses', lang),
                    Helpers.formatCurrency(totalExpenses),
                    Icons.money_off,
                    Colors.red,
                  ),
                  const Divider(height: 16),
                  _buildStatRow(
                    AppTranslations.translate('average_expense', lang),
                    Helpers.formatCurrency(averageExpense),
                    Icons.trending_up,
                    Colors.orange,
                  ),
                  const Divider(height: 16),
                  _buildStatRow(
                    AppTranslations.translate('monthly_income', lang),
                    Helpers.formatCurrency(user.monthlyIncome),
                    Icons.account_balance,
                    Colors.green,
                  ),
                  const Divider(height: 16),
                  _buildStatRow(
                    AppTranslations.translate('savings', lang),
                    Helpers.formatCurrency(savings),
                    Icons.savings,
                    savings >= 0 ? Colors.green : Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // الإعدادات
            Text(
              AppTranslations.translate('settings', lang),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSettingsTile(
                    icon: Icons.notifications,
                    title: AppTranslations.translate('notifications', lang),
                    subtitle: AppTranslations.translate('settings', lang),
                    trailing: Switch(
                      value: true,
                      onChanged: (_) {},
                      activeColor: AppColors.primary,
                    ),
                  ),
                  _buildSettingsTile(
                    icon: Icons.language,
                    title: AppTranslations.translate('language', lang),
                    subtitle: languageProvider.isArabic ? 'العربية' : 'English',
                    trailing: Switch(
                      value: !languageProvider.isArabic,
                      onChanged: (_) {
                        languageProvider.toggleLanguage();
                      },
                      activeColor: AppColors.primary,
                    ),
                  ),
                  _buildSettingsTile(
                    icon: Icons.dark_mode,
                    title: AppTranslations.translate('dark_mode', lang),
                    subtitle: themeProvider.isDarkMode
                        ? AppTranslations.translate('active', lang)
                        : AppTranslations.translate('inactive', lang),
                    trailing: Switch(
                      value: themeProvider.isDarkMode,
                      onChanged: (_) {
                        themeProvider.toggleTheme();
                      },
                      activeColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // تسجيل الخروج
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  '🚪 ${AppTranslations.translate('logout', lang)}',
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ),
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

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
