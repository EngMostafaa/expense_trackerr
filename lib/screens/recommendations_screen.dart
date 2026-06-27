// lib/screens/recommendations_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recommendations_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/app_translations.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<RecommendationsProvider>(
      context,
      listen: false,
    );
    await provider.loadRecommendations();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RecommendationsProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('ai_recommendations', lang)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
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
                  _buildRecommendationsList(provider, lang),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(RecommendationsProvider provider, String lang) {
    final data = provider.data;
    if (data == null) return const SizedBox.shrink();

    final current = data['current_month_total'] ?? 0;
    final last = data['last_month_total'] ?? 0;
    final change = data['change_percentage'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.gradientStart, AppColors.gradientEnd],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(
                'هذا الشهر',
                Helpers.formatCurrency(current),
                Icons.money_off,
                Colors.white,
              ),
              _buildSummaryItem(
                'الشهر الماضي',
                Helpers.formatCurrency(last),
                Icons.calendar_today,
                Colors.white70,
              ),
              _buildSummaryItem(
                'التغيير',
                '${change.toStringAsFixed(1)}%',
                change > 0 ? Icons.trending_up : Icons.trending_down,
                change > 0 ? Colors.red : Colors.green,
              ),
            ],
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

  Widget _buildRecommendationsList(
    RecommendationsProvider provider,
    String lang,
  ) {
    final data = provider.data;
    final recommendations = data?['recommendations'] as List? ?? [];

    if (recommendations.isEmpty) {
      return const Center(child: Text('لا توجد نصائح حالياً'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '💡 نصائح مخصصة',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...recommendations.map((item) {
          final type = item['type'] ?? 'info';
          return _buildRecommendationCard(item, type);
        }),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> item, String type) {
    Color color;
    IconData icon;

    switch (type) {
      case 'warning':
        color = Colors.red;
        icon = Icons.warning;
        break;
      case 'success':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'tip':
        color = Colors.blue;
        icon = Icons.lightbulb;
        break;
      default:
        color = Colors.orange;
        icon = Icons.info;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  item['description'] ?? '',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  '💡 ${item['advice'] ?? ''}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
