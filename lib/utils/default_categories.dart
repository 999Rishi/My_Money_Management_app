import 'package:flutter/material.dart';
import '../models/category_model.dart';

class DefaultCategories {
  static List<CategoryModel> get expenseCategories => [
    CategoryModel(
      id: 'exp_food',
      name: 'Food & Dining',
      type: 'expense',
      iconCode: Icons.restaurant.codePoint,
      colorValue: Colors.orange.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_transport',
      name: 'Transportation',
      type: 'expense',
      iconCode: Icons.directions_car.codePoint,
      colorValue: Colors.blue.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_shopping',
      name: 'Shopping',
      type: 'expense',
      iconCode: Icons.shopping_bag.codePoint,
      colorValue: Colors.purple.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_entertainment',
      name: 'Entertainment',
      type: 'expense',
      iconCode: Icons.movie.codePoint,
      colorValue: Colors.pink.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_bills',
      name: 'Bills & Utilities',
      type: 'expense',
      iconCode: Icons.receipt_long.codePoint,
      colorValue: Colors.red.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_health',
      name: 'Healthcare',
      type: 'expense',
      iconCode: Icons.local_hospital.codePoint,
      colorValue: Colors.green.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_education',
      name: 'Education',
      type: 'expense',
      iconCode: Icons.school.codePoint,
      colorValue: Colors.indigo.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_travel',
      name: 'Travel',
      type: 'expense',
      iconCode: Icons.flight.codePoint,
      colorValue: Colors.teal.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_rent',
      name: 'Rent',
      type: 'expense',
      iconCode: Icons.home.codePoint,
      colorValue: Colors.brown.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_insurance',
      name: 'Insurance',
      type: 'expense',
      iconCode: Icons.security.codePoint,
      colorValue: Colors.blueGrey.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'exp_other',
      name: 'Other',
      type: 'expense',
      iconCode: Icons.more_horiz.codePoint,
      colorValue: Colors.grey.toARGB32(),
      isDefault: true,
    ),
  ];

  static List<CategoryModel> get incomeCategories => [
    CategoryModel(
      id: 'inc_salary',
      name: 'Salary',
      type: 'income',
      iconCode: Icons.attach_money.codePoint,
      colorValue: Colors.green.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'inc_business',
      name: 'Business',
      type: 'income',
      iconCode: Icons.business.codePoint,
      colorValue: Colors.blue.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'inc_investment',
      name: 'Investment',
      type: 'income',
      iconCode: Icons.trending_up.codePoint,
      colorValue: Colors.teal.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'inc_freelance',
      name: 'Freelance',
      type: 'income',
      iconCode: Icons.work.codePoint,
      colorValue: Colors.purple.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'inc_gift',
      name: 'Gift',
      type: 'income',
      iconCode: Icons.card_giftcard.codePoint,
      colorValue: Colors.pink.toARGB32(),
      isDefault: true,
    ),
    CategoryModel(
      id: 'inc_other',
      name: 'Other',
      type: 'income',
      iconCode: Icons.more_horiz.codePoint,
      colorValue: Colors.grey.toARGB32(),
      isDefault: true,
    ),
  ];

  static List<CategoryModel> get allCategories => [
    ...expenseCategories,
    ...incomeCategories,
  ];
}
