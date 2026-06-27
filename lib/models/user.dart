// lib/models/user.dart

class User {
  final String id;
  final String username;
  final String email;
  final String? fullName;
  final double monthlyIncome;
  final DateTime createdAt;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.fullName,
    this.monthlyIncome = 0,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? json['_id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'],
      monthlyIncome: (json['monthly_income'] ?? 0).toDouble(),
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'full_name': fullName,
      'monthly_income': monthlyIncome,
    };
  }

  User copyWith({
    String? username,
    String? email,
    String? fullName,
    double? monthlyIncome,
  }) {
    return User(
      id: id,
      username: username ?? this.username,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      createdAt: createdAt,
    );
  }
}
