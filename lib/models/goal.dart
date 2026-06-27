// lib/models/goal.dart

class Goal {
  final String? id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime targetDate;
  final String icon;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double percentage;
  final int remainingDays;
  final double suggestedMonthlySaving;

  Goal({
    this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    required this.targetDate,
    this.icon = '🎯',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
    this.percentage = 0,
    this.remainingDays = 0,
    this.suggestedMonthlySaving = 0,
  });

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: json['_id'] ?? json['id'],
      title: json['title'] ?? '',
      targetAmount: (json['target_amount'] ?? 0).toDouble(),
      savedAmount: (json['saved_amount'] ?? 0).toDouble(),
      targetDate: DateTime.parse(json['target_date']),
      icon: json['icon'] ?? '🎯',
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      percentage: (json['percentage'] ?? 0).toDouble(),
      remainingDays: json['remaining_days'] ?? 0,
      suggestedMonthlySaving: (json['suggested_monthly_saving'] ?? 0)
          .toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'target_amount': targetAmount,
      'target_date': targetDate.toIso8601String(),
      'icon': icon,
    };
  }
}
