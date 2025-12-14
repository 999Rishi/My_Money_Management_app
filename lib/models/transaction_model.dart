import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String type; // 'income' or 'expense'

  @HiveField(3)
  String categoryId;

  @HiveField(4)
  String paymentMethod; // Cash, Card, UPI, etc.

  @HiveField(5)
  String notes;

  @HiveField(6)
  DateTime date;

  @HiveField(7)
  DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.paymentMethod,
    this.notes = '',
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'type': type,
    'categoryId': categoryId,
    'paymentMethod': paymentMethod,
    'notes': notes,
    'date': date.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'],
        amount: json['amount'].toDouble(),
        type: json['type'],
        categoryId: json['categoryId'],
        paymentMethod: json['paymentMethod'],
        notes: json['notes'] ?? '',
        date: DateTime.parse(json['date']),
        createdAt: DateTime.parse(json['createdAt']),
      );
}
