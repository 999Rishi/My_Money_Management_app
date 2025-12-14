import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 2)
class BudgetModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String categoryId;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String period; // 'monthly', 'weekly', 'yearly'

  @HiveField(4)
  DateTime startDate;

  @HiveField(5)
  DateTime endDate;

  @HiveField(6)
  bool isActive;

  BudgetModel({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.period = 'monthly',
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'categoryId': categoryId,
    'amount': amount,
    'period': period,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'isActive': isActive,
  };

  factory BudgetModel.fromJson(Map<String, dynamic> json) => BudgetModel(
    id: json['id'],
    categoryId: json['categoryId'],
    amount: json['amount'].toDouble(),
    period: json['period'] ?? 'monthly',
    startDate: DateTime.parse(json['startDate']),
    endDate: DateTime.parse(json['endDate']),
    isActive: json['isActive'] ?? true,
  );
}
