// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/app_translations.dart';
import '../widgets/expense_card.dart';
import '../widgets/category_chart.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';
import 'filter_screen.dart';
import '../models/expense.dart';
import 'profile_screen.dart';
import 'ai_analysis_screen.dart';
import 'predictions_screen.dart';
import 'recurring_expenses_screen.dart';
import 'goals_screen.dart';
import 'insights_screen.dart';
import 'recommendations_screen.dart';
import 'voice_expense_screen.dart';
import 'chat_screen.dart';
import '../services/pdf_service.dart';
import '../services/excel_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  bool _showAll = false;

  ExpenseCategory? _selectedCategory;
  DateTime? _startDate;
  DateTime? _endDate;
  final ExcelService _excelService = ExcelService();
  bool _isSelectMode = false;
  final Set<String> _selectedExpenseIds = {};
  final PDFService _pdfService = PDFService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _exportExcel() async {
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (expenseProvider.expenses.isEmpty) {
      Helpers.showSnackBar(context, 'لا توجد مصاريف لتصديرها', isError: true);
      return;
    }

    try {
      final userName =
          authProvider.user?.fullName ??
          authProvider.user?.username ??
          'مستخدم';
      final file = await _excelService.generateExpenseExcel(
        expenseProvider.expenses,
        userName,
      );
      await _excelService.shareExcel(file);
    } catch (e) {
      Helpers.showSnackBar(context, '❌ فشل تصدير Excel: $e', isError: true);
    }
  }

  Future<void> _loadData() async {
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    await Future.wait([
      expenseProvider.loadExpenses(
        category: _selectedCategory?.englishName,
        startDate: _startDate,
        endDate: _endDate,
      ),
      expenseProvider.loadDashboard(),
    ]);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _exportPDF() async {
    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (expenseProvider.expenses.isEmpty) {
      Helpers.showSnackBar(context, 'لا توجد مصاريف لتصديرها', isError: true);
      return;
    }

    try {
      final userName =
          authProvider.user?.fullName ??
          authProvider.user?.username ??
          'مستخدم';
      final file = await _pdfService.generateExpensePDF(
        expenseProvider.expenses,
        userName,
      );
      await _pdfService.sharePDF(file);
    } catch (e) {
      Helpers.showSnackBar(context, '❌ فشل تصدير PDF: $e', isError: true);
    }
  }

  void _toggleSelectMode() {
    setState(() {
      _isSelectMode = !_isSelectMode;
      if (!_isSelectMode) {
        _selectedExpenseIds.clear();
      }
    });
  }

  void _toggleExpenseSelection(String id) {
    setState(() {
      if (_selectedExpenseIds.contains(id)) {
        _selectedExpenseIds.remove(id);
      } else {
        _selectedExpenseIds.add(id);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      final expenseProvider = Provider.of<ExpenseProvider>(
        context,
        listen: false,
      );
      final allIds = expenseProvider.expenses.map((e) => e.id!).toSet();

      if (_selectedExpenseIds.length == allIds.length) {
        _selectedExpenseIds.clear();
      } else {
        _selectedExpenseIds.addAll(allIds);
      }
    });
  }

  Future<void> _deleteSelectedExpenses() async {
    if (_selectedExpenseIds.isEmpty) return;

    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final lang = languageProvider.languageCode;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppTranslations.translate('confirm_bulk_delete', lang)),
        content: Text(
          AppTranslations.translateWithParams('bulk_delete_message', lang, {
            'count': _selectedExpenseIds.length.toString(),
          }),
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppTranslations.translate('cancel', lang)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppTranslations.translate('delete_all', lang)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final expenseProvider = Provider.of<ExpenseProvider>(
      context,
      listen: false,
    );

    int deletedCount = 0;
    for (final id in _selectedExpenseIds) {
      final success = await expenseProvider.deleteExpense(id);
      if (success) deletedCount++;
    }

    if (!mounted) return;

    setState(() {
      _selectedExpenseIds.clear();
      _isSelectMode = false;
    });

    await _loadData();

    Helpers.showSnackBar(
      context,
      AppTranslations.translateWithParams('bulk_delete_success', lang, {
        'count': deletedCount.toString(),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    if (_isLoading || expenseProvider.isLoading) {
      return Scaffold(
        body: Center(child: Text(AppTranslations.translate('loading', lang))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSelectMode
            ? Text(
                '${AppTranslations.translate('select', lang)} ${_selectedExpenseIds.length} ${AppTranslations.translate('expenses', lang)}',
              )
            : Text(AppTranslations.translate('home', lang)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        actions: [
          if (!_isSelectMode)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                switch (value) {
                  case 'filter':
                    _openFilter();
                    break;
                  case 'export_pdf':
                    _exportPDF();
                    break;
                  case 'export_excel':
                    _exportExcel();
                    break;
                  case 'select':
                    if (expenseProvider.expenses.isNotEmpty) {
                      _toggleSelectMode();
                    }
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'filter',
                  child: Row(
                    children: [
                      Icon(Icons.filter_list, size: 18),
                      SizedBox(width: 8),
                      Text('فلترة'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'export_pdf',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf, size: 18),
                      SizedBox(width: 8),
                      Text('PDF'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'export_excel',
                  child: Row(
                    children: [
                      Icon(Icons.table_chart, size: 18),
                      SizedBox(width: 8),
                      Text('Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'select',
                  child: Row(
                    children: [
                      Icon(Icons.checklist, size: 18),
                      SizedBox(width: 8),
                      Text('اختيار'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      drawer: _buildDrawer(authProvider, lang),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isSelectMode) ...[
                    _buildWelcomeSection(authProvider, lang),
                    const SizedBox(height: 16),
                    _buildSummaryCard(expenseProvider, lang),
                    const SizedBox(height: 24),
                    if (expenseProvider.dashboardData != null)
                      CategoryChart(data: expenseProvider.dashboardData!),
                    const SizedBox(height: 24),
                  ],
                  _buildRecentExpenses(expenseProvider, lang),
                ],
              ),
            ),
            // ✅ زر الشات العائم
            Positioned(
              bottom: 80,
              right: 16,
              child: FloatingActionButton(
                heroTag: 'chat_fab',
                onPressed: () {
                  Navigator.pushNamed(context, '/chat');
                },
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.android, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isSelectMode
          ? null
          : FloatingActionButton(
              heroTag: null,
              onPressed: () async {
                final result = await Navigator.pushNamed(
                  context,
                  '/add_expense',
                );
                if (result == true) {
                  _loadData();
                }
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }

  Widget _buildDrawer(AuthProvider authProvider, String lang) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.account_balance_wallet,
                      size: 28,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    authProvider.user?.fullName ??
                        authProvider.user?.username ??
                        'مستخدم',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    authProvider.user?.email ?? '',
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
            _buildDrawerTile(
              icon: Icons.person_outline,
              title: AppTranslations.translate('profile', lang),
              onTap: () => _navigateTo(context, '/profile'),
            ),
            _buildDrawerTile(
              icon: Icons.account_balance_wallet_outlined,
              title: AppTranslations.translate('budget', lang),
              onTap: () => _navigateTo(context, '/budget'),
            ),
            _buildDrawerTile(
              icon: Icons.flag_outlined,
              title: AppTranslations.translate('goals', lang),
              onTap: () => _navigateTo(context, '/goals'),
            ),
            const Divider(height: 1),
            _buildDrawerTile(
              icon: Icons.auto_awesome,
              title: AppTranslations.translate('ai_analysis', lang),
              onTap: () => _navigateTo(context, '/ai_analysis'),
            ),
            _buildDrawerTile(
              icon: Icons.trending_up,
              title: AppTranslations.translate('predictions', lang),
              onTap: () => _navigateTo(context, '/predictions'),
            ),
            _buildDrawerTile(
              icon: Icons.insights,
              title: AppTranslations.translate('insights_title', lang),
              onTap: () => _navigateTo(context, '/insights'),
            ),
            _buildDrawerTile(
              icon: Icons.lightbulb,
              title: AppTranslations.translate('ai_recommendations', lang),
              onTap: () => _navigateTo(context, '/recommendations'),
            ),
            const Divider(height: 1),
            _buildDrawerTile(
              icon: Icons.mic,
              title: AppTranslations.translate('voice_expense', lang),
              onTap: () => _navigateTo(context, '/voice'),
            ),
            // ✅ نشيل الشات من الـ Drawer عشان موجود عائم
            // _buildDrawerTile(
            //   icon: Icons.android,
            //   title: AppTranslations.translate('chatbot', lang),
            //   onTap: () => _navigateTo(context, '/chat'),
            // ),
            const Divider(height: 1),
            _buildDrawerTile(
              icon: Icons.repeat,
              title: AppTranslations.translate('recurring_expenses', lang),
              onTap: () => _navigateTo(context, '/recurring'),
            ),
            _buildDrawerTile(
              icon: Icons.filter_list,
              title: AppTranslations.translate('filter', lang),
              onTap: () => _openFilter(),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red, size: 22),
              title: Text(
                AppTranslations.translate('logout', lang),
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
      dense: true,
    );
  }

  void _navigateTo(BuildContext context, String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  Future<void> _openFilter() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilterScreen(
          selectedCategory: _selectedCategory,
          startDate: _startDate,
          endDate: _endDate,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        _selectedCategory = result['category'];
        _startDate = result['startDate'];
        _endDate = result['endDate'];
      });
      _loadData();
    }
  }

  Widget _buildWelcomeSection(AuthProvider authProvider, String lang) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Icon(Icons.person, color: AppColors.primary, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${AppTranslations.translate('welcome', lang)}، ${authProvider.user?.fullName ?? authProvider.user?.username ?? ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                AppTranslations.translate('login_subtitle', lang),
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentExpenses(ExpenseProvider expenseProvider, String lang) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _isSelectMode
                  ? AppTranslations.translate('select_expenses', lang)
                  : AppTranslations.translate('recent_expenses', lang),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            if (!_isSelectMode)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showAll = !_showAll;
                  });
                },
                child: Text(
                  _showAll
                      ? AppTranslations.translate('show_less', lang)
                      : AppTranslations.translate('show_all', lang),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (expenseProvider.expenses.isEmpty)
          _buildEmptyState(lang)
        else
          ...expenseProvider.expenses
              .take(_showAll ? expenseProvider.expenses.length : 3)
              .map(
                (expense) => ExpenseCard(
                  expense: expense,
                  isSelectMode: _isSelectMode,
                  isSelected: _selectedExpenseIds.contains(expense.id),
                  onTap: _isSelectMode
                      ? () => _toggleExpenseSelection(expense.id!)
                      : () async {
                          final result = await Navigator.pushNamed(
                            context,
                            '/expense_details',
                            arguments: expense,
                          );
                          if (result == true) {
                            _loadData();
                          }
                        },
                  onLongPress: _isSelectMode
                      ? null
                      : () {
                          if (!_isSelectMode) {
                            _toggleSelectMode();
                            _toggleExpenseSelection(expense.id!);
                          }
                        },
                ),
              ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildEmptyState(String lang) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.inbox, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              AppTranslations.translate('no_expenses', lang),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppTranslations.translate('add_first_expense', lang),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(ExpenseProvider provider, String lang) {
    final data = provider.dashboardData;
    final total = provider.totalExpenses;
    final change = data?['change_percentage'] ?? 0.0;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppTranslations.translate('total_expenses', lang),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              GestureDetector(
                onTap: () {
                  final now = DateTime.now();
                  final startOfMonth = DateTime(now.year, now.month, 1);
                  final endOfMonth = DateTime(
                    now.year,
                    now.month + 1,
                    1,
                  ).subtract(const Duration(days: 1));

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FilterScreen(
                        startDate: startOfMonth,
                        endDate: endOfMonth,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    AppTranslations.translate('this_month', lang),
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            Helpers.formatCurrency(total),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                change >= 0 ? Icons.trending_up : Icons.trending_down,
                color: change >= 0 ? Colors.red : Colors.green,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${change.abs().toStringAsFixed(1)}% ${change >= 0 ? AppTranslations.translate('increase', lang) : AppTranslations.translate('decrease', lang)} ${AppTranslations.translate('last_month', lang)}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                AppTranslations.translate('expense_count', lang),
                '${data?['expense_count'] ?? provider.expenses.length}',
                Icons.receipt_long,
              ),
              _buildSummaryItem(
                AppTranslations.translate('top_category', lang),
                data?['top_category'] ??
                    provider.topCategory ??
                    AppTranslations.translate('no_data', lang),
                Icons.category,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('تسجيل الخروج'),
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
}
