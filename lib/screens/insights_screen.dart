// lib/screens/insights_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/insights_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/app_translations.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<InsightsProvider>(context, listen: false);
    await provider.loadInsights();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<InsightsProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('insights_title', lang)),
        backgroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppTranslations.translate('loading', lang)),
                ],
              ),
            )
          : provider.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: Text(AppTranslations.translate('retry', lang)),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSummaryCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildComparisonCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildTopCategoryCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildTopDayCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildWeekdayCard(provider, lang),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(InsightsProvider provider, String lang) {
    final data = provider.insights;
    if (data == null) return const SizedBox.shrink();

    final current = data['current_month'] ?? {};
    final avg = data['average_daily'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem(
            AppTranslations.translate('total_spent', lang),
            Helpers.formatCurrency(current['total'] ?? 0),
            Icons.money_off,
            Colors.white,
          ),
          _buildSummaryItem(
            AppTranslations.translate('expense_count', lang),
            (current['count'] ?? 0).toString(),
            Icons.receipt_long,
            Colors.white70,
          ),
          _buildSummaryItem(
            AppTranslations.translate('daily_average', lang),
            Helpers.formatCurrency(avg),
            Icons.calendar_today,
            Colors.white70,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: TextStyle(color: color, fontSize: 10)),
      ],
    );
  }

  Widget _buildComparisonCard(InsightsProvider provider, String lang) {
    final data = provider.insights;
    if (data == null) return const SizedBox.shrink();

    final current = data['current_month'] ?? {};
    final last = data['last_month'] ?? {};
    final comparison = data['comparison'] ?? {};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTranslations.translate('monthly_comparison', lang),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildComparisonItem(
                  AppTranslations.translate('this_month', lang),
                  Helpers.formatCurrency(current['total'] ?? 0),
                  Colors.blue,
                ),
                _buildComparisonItem(
                  AppTranslations.translate('last_month', lang),
                  Helpers.formatCurrency(last['total'] ?? 0),
                  Colors.grey,
                ),
                _buildComparisonItem(
                  AppTranslations.translate('change', lang),
                  '${(comparison['change_percentage'] ?? 0).toStringAsFixed(1)}%',
                  (comparison['is_increased'] ?? false)
                      ? Colors.red
                      : Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildTopCategoryCard(InsightsProvider provider, String lang) {
    final data = provider.insights;
    if (data == null) return const SizedBox.shrink();

    final top = data['top_category'] ?? {};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.category, color: Colors.orange),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppTranslations.translate('top_category', lang),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    top['name'] ?? AppTranslations.translate('no_data', lang),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${Helpers.formatCurrency(top['amount'] ?? 0)} (${(top['percentage'] ?? 0).toStringAsFixed(1)}%)',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopDayCard(InsightsProvider provider, String lang) {
    final data = provider.insights;
    if (data == null) return const SizedBox.shrink();

    final top = data['top_day'] ?? {};

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.purple.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.calendar_today, color: Colors.purple),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppTranslations.translate('top_day', lang),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    top['date'] ?? AppTranslations.translate('no_data', lang),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    Helpers.formatCurrency(top['amount'] ?? 0),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekdayCard(InsightsProvider provider, String lang) {
    final data = provider.insights;
    if (data == null) return const SizedBox.shrink();

    final weekdays = data['weekday_spending'] ?? {};
    if (weekdays.isEmpty) return const SizedBox.shrink();

    final order = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final sorted = weekdays.entries.toList()
      ..sort((a, b) => order.indexOf(a.key).compareTo(order.indexOf(b.key)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTranslations.translate('daily_spending', lang),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...sorted.map((entry) {
              final maxValue = weekdays.values.fold(
                0.0,
                (max, v) => v > max ? v : max,
              );
              final percentage = maxValue > 0
                  ? (entry.value / maxValue) * 100
                  : 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text(
                        AppTranslations.translate(
                          entry.key.toLowerCase(),
                          lang,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 8,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Helpers.formatCurrency(entry.value),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
