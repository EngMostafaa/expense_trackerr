// lib/screens/predictions_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prediction_provider.dart';
import '../providers/language_provider.dart';
import '../l10n/app_translations.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final provider = Provider.of<PredictionProvider>(context, listen: false);
    await provider.loadPredictions();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PredictionProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final lang = languageProvider.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate('predictions', lang)),
        backgroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(AppTranslations.translate('predictions_loading', lang)),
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
                  Text(AppTranslations.translate('predictions_error', lang)),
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
                  _buildPredictionCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildBudgetAlertCard(provider, lang),
                  const SizedBox(height: 16),
                  _buildRecommendationsCard(provider, lang),
                ],
              ),
            ),
    );
  }

  Widget _buildPredictionCard(PredictionProvider provider, String lang) {
    final data = provider.predictions;
    if (data == null) return const SizedBox.shrink();

    final trend = data['trend'] ?? 'stable';
    String trendText;
    Color trendColor;

    switch (trend) {
      case 'increasing':
        trendText = AppTranslations.translate('increasing', lang);
        trendColor = Colors.red;
        break;
      case 'decreasing':
        trendText = AppTranslations.translate('decreasing', lang);
        trendColor = Colors.green;
        break;
      default:
        trendText = AppTranslations.translate('stable', lang);
        trendColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
            AppTranslations.translate('next_month_prediction', lang),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPredictionItem(
                AppTranslations.translate('predicted_total', lang),
                Helpers.formatCurrency(data['predicted_total'] ?? 0),
                Icons.trending_up,
                Colors.white,
              ),
              _buildPredictionItem(
                AppTranslations.translate('predicted_daily_average', lang),
                Helpers.formatCurrency(data['predicted_daily_average'] ?? 0),
                Icons.calendar_today,
                Colors.white70,
              ),
              _buildPredictionItem(
                AppTranslations.translate('trend', lang),
                trendText,
                Icons.show_chart,
                trendColor,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionItem(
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

  Widget _buildBudgetAlertCard(PredictionProvider provider, String lang) {
    final data = provider.predictions;
    final alert = data?['budget_alert'];
    if (alert == null) return const SizedBox.shrink();

    final isExceeded = alert['is_exceeded'] ?? false;

    return Card(
      color: isExceeded ? Colors.red.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              isExceeded ? Icons.warning : Icons.warning_amber,
              color: isExceeded ? Colors.red : Colors.orange,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isExceeded
                        ? AppTranslations.translate('exceeded_expected', lang)
                        : AppTranslations.translate('early_warning', lang),
                    style: TextStyle(
                      color: isExceeded ? Colors.red : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(alert['message'] ?? ''),
                  if (alert['days_remaining'] != null)
                    Text(
                      AppTranslations.translateWithParams(
                        'days_remaining',
                        lang,
                        {'days': alert['days_remaining'].toString()},
                      ),
                      style: const TextStyle(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard(PredictionProvider provider, String lang) {
    final data = provider.predictions;
    final recommendations = data?['recommendations'] as List? ?? [];

    if (recommendations.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppTranslations.translate('proactive_tips', lang),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...recommendations.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 16)),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
