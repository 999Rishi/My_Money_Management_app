import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/note_model.dart';
import '../utils/constants.dart';
import '../utils/default_categories.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Future<void> init() async {
    // On web, Hive uses IndexedDB and doesn't need a path
    if (kIsWeb) {
      await Hive.initFlutter();
    } else {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(appDocumentDir.path);
    }

    // Register adapters
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(NoteModelAdapter());

    // Open boxes
    await Hive.openBox<TransactionModel>(AppConstants.transactionsBox);
    await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
    await Hive.openBox<BudgetModel>(AppConstants.budgetsBox);
    await Hive.openBox<NoteModel>(AppConstants.notesBox);
    await Hive.openBox(AppConstants.settingsBox);

    // Initialize default categories if first launch
    final settingsBox = Hive.box(AppConstants.settingsBox);
    final isFirstLaunch = settingsBox.get(
      AppConstants.firstLaunchKey,
      defaultValue: true,
    );

    if (isFirstLaunch) {
      await _initializeDefaultCategories();
      await settingsBox.put(AppConstants.firstLaunchKey, false);
    }
  }

  static Future<void> _initializeDefaultCategories() async {
    final categoriesBox = Hive.box<CategoryModel>(AppConstants.categoriesBox);
    for (var category in DefaultCategories.allCategories) {
      await categoriesBox.put(category.id, category);
    }
  }

  // Transaction Methods
  Box<TransactionModel> get transactionsBox =>
      Hive.box<TransactionModel>(AppConstants.transactionsBox);

  Future<void> addTransaction(TransactionModel transaction) async {
    await transactionsBox.put(transaction.id, transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await transactionsBox.put(transaction.id, transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await transactionsBox.delete(id);
  }

  List<TransactionModel> getAllTransactions() {
    return transactionsBox.values.toList();
  }

  // Category Methods
  Box<CategoryModel> get categoriesBox =>
      Hive.box<CategoryModel>(AppConstants.categoriesBox);

  Future<void> addCategory(CategoryModel category) async {
    await categoriesBox.put(category.id, category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await categoriesBox.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    final category = categoriesBox.get(id);
    if (category != null && !category.isDefault) {
      await categoriesBox.delete(id);
    }
  }

  List<CategoryModel> getAllCategories() {
    return categoriesBox.values.toList();
  }

  CategoryModel? getCategory(String id) {
    return categoriesBox.get(id);
  }

  // Budget Methods
  Box<BudgetModel> get budgetsBox =>
      Hive.box<BudgetModel>(AppConstants.budgetsBox);

  Future<void> addBudget(BudgetModel budget) async {
    await budgetsBox.put(budget.id, budget);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await budgetsBox.put(budget.id, budget);
  }

  Future<void> deleteBudget(String id) async {
    await budgetsBox.delete(id);
  }

  List<BudgetModel> getAllBudgets() {
    return budgetsBox.values.toList();
  }

  // Note Methods
  Box<NoteModel> get notesBox => Hive.box<NoteModel>(AppConstants.notesBox);

  Future<void> addNote(NoteModel note) async {
    await notesBox.put(note.id, note);
  }

  Future<void> updateNote(NoteModel note) async {
    await notesBox.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    await notesBox.delete(id);
  }

  List<NoteModel> getAllNotes() {
    return notesBox.values.toList();
  }

  // Settings Methods
  Box get settingsBox => Hive.box(AppConstants.settingsBox);

  T getSetting<T>(String key, T defaultValue) {
    return settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> setSetting(String key, dynamic value) async {
    await settingsBox.put(key, value);
  }

  // Clear all data
  Future<void> clearAllData() async {
    await transactionsBox.clear();
    await budgetsBox.clear();
    await notesBox.clear();

    // Re-initialize default categories
    await categoriesBox.clear();
    await _initializeDefaultCategories();
  }
}
