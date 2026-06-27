// lib/widgets/category_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class CategoryChart extends StatelessWidget {
  final Map<String, dynamic> data;

  const CategoryChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final categories =
        data['category_distribution'] as Map<String, dynamic>? ?? {};
    final total = data['total_spent'] ?? 0.0;

    if (categories.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'لا توجد بيانات للرسم البياني',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    // تحويل البيانات إلى قائمة
    final entries = categories.entries
        .map((e) => e as MapEntry<String, dynamic>)
        .toList();
    final colors = [
      AppColors.food,
      AppColors.transport,
      AppColors.bills,
      AppColors.entertainment,
      AppColors.shopping,
      AppColors.health,
      AppColors.education,
      AppColors.other,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع المصاريف',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((indexEntry) {
                  final index = indexEntry.key;
                  final entry = indexEntry.value;
                  final percentage = (entry.value / total) * 100;

                  return PieChartSectionData(
                    color: colors[index % colors.length],
                    value: entry.value,
                    title: '${percentage.toStringAsFixed(1)}%',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 0,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entries.asMap().entries.map((indexEntry) {
              final index = indexEntry.key;
              final entry = indexEntry.value;
              final percentage = (entry.value / total) * 100;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors[index % colors.length].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${entry.key} (${percentage.toStringAsFixed(0)}%)',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
