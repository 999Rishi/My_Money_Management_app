import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String type; // 'income' or 'expense'

  @HiveField(3)
  int iconCode;

  @HiveField(4)
  int colorValue;

  @HiveField(5)
  bool isDefault;

  CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconCode,
    required this.colorValue,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'iconCode': iconCode,
    'colorValue': colorValue,
    'isDefault': isDefault,
  };

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    name: json['name'],
    type: json['type'],
    iconCode: json['iconCode'],
    colorValue: json['colorValue'],
    isDefault: json['isDefault'] ?? false,
  );
}
