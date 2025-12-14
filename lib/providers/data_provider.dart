import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/note_model.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';

class DataProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final NotificationService _notificationService = NotificationService();

  List<TransactionModel> _transactions = [];
  List<CategoryModel> _categories = [];
  List<BudgetModel> _budgets = [];
  List<NoteModel> _notes = [];
  String _currency = AppConstants.defaultCurrency;

  DataProvider() {
    loadData();
  }

  // Getters
  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get categories => _categories;
  List<BudgetModel> get budgets => _budgets;
  List<NoteModel> get notes => _notes;
  String get currency => _currency;
  String get currencySymbol => AppConstants.currencies[_currency] ?? '\$';

  // Load all data
  Future<void> loadData() async {
    _transactions = _db.getAllTransactions();
    _categories = _db.getAllCategories();
    _budgets = _db.getAllBudgets();
    _notes = _db.getAllNotes();
    _currency = _db.getSetting<String>(
      AppConstants.currencyKey,
      AppConstants.defaultCurrency,
    );
    notifyListeners();
  }

  // Transaction Methods
  Future<void> addTransaction(TransactionModel transaction) async {
    await _db.addTransaction(transaction);
    _transactions = _db.getAllTransactions();
    await _checkBudget(transaction);
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await _db.updateTransaction(transaction);
    _transactions = _db.getAllTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    _transactions = _db.getAllTransactions();
    notifyListeners();
  }

  // Category Methods
  Future<void> addCategory(CategoryModel category) async {
    await _db.addCategory(category);
    _categories = _db.getAllCategories();
    notifyListeners();
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _db.updateCategory(category);
    _categories = _db.getAllCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    _categories = _db.getAllCategories();
    notifyListeners();
  }

  CategoryModel? getCategory(String id) {
    return _db.getCategory(id);
  }

  List<CategoryModel> getCategoriesByType(String type) {
    return _categories.where((c) => c.type == type).toList();
  }

  // Budget Methods
  Future<void> addBudget(BudgetModel budget) async {
    await _db.addBudget(budget);
    _budgets = _db.getAllBudgets();
    notifyListeners();
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await _db.updateBudget(budget);
    _budgets = _db.getAllBudgets();
    notifyListeners();
  }

  Future<void> deleteBudget(String id) async {
    await _db.deleteBudget(id);
    _budgets = _db.getAllBudgets();
    notifyListeners();
  }

  // Note Methods
  Future<void> addNote(NoteModel note) async {
    await _db.addNote(note);
    _notes = _db.getAllNotes();

    // Schedule notification if reminder is set
    if (note.reminderDate != null &&
        note.reminderDate!.isAfter(DateTime.now())) {
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      note.notificationId = notificationId;
      await _db.updateNote(note);

      await _notificationService.scheduleNotification(
        id: notificationId,
        title: 'Reminder: ${note.title}',
        body: note.content,
        scheduledTime: note.reminderDate!,
      );
    }

    notifyListeners();
  }

  Future<void> updateNote(NoteModel note) async {
    // Cancel old notification if exists
    if (note.notificationId != null) {
      await _notificationService.cancelNotification(note.notificationId!);
    }

    // Schedule new notification if reminder is set
    if (note.reminderDate != null &&
        note.reminderDate!.isAfter(DateTime.now())) {
      final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      note.notificationId = notificationId;

      await _notificationService.scheduleNotification(
        id: notificationId,
        title: 'Reminder: ${note.title}',
        body: note.content,
        scheduledTime: note.reminderDate!,
      );
    }

    await _db.updateNote(note);
    _notes = _db.getAllNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    if (note.notificationId != null) {
      await _notificationService.cancelNotification(note.notificationId!);
    }

    await _db.deleteNote(id);
    _notes = _db.getAllNotes();
    notifyListeners();
  }

  // Currency Methods
  Future<void> setCurrency(String currency) async {
    _currency = currency;
    await _db.setSetting(AppConstants.currencyKey, currency);
    notifyListeners();
  }

  // Analytics Methods
  double getTotalIncome({DateTime? startDate, DateTime? endDate}) {
    return _transactions
        .where((t) => t.type == AppConstants.typeIncome)
        .where((t) => startDate == null || t.date.isAfter(startDate))
        .where((t) => endDate == null || t.date.isBefore(endDate))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalExpense({DateTime? startDate, DateTime? endDate}) {
    return _transactions
        .where((t) => t.type == AppConstants.typeExpense)
        .where((t) => startDate == null || t.date.isAfter(startDate))
        .where((t) => endDate == null || t.date.isBefore(endDate))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalBalance => getTotalIncome() - getTotalExpense();

  Map<String, double> getCategoryExpenses({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    Map<String, double> categoryTotals = {};

    _transactions
        .where((t) => t.type == AppConstants.typeExpense)
        .where((t) => startDate == null || t.date.isAfter(startDate))
        .where((t) => endDate == null || t.date.isBefore(endDate))
        .forEach((t) {
          final category = getCategory(t.categoryId);
          final categoryName = category?.name ?? 'Unknown';
          categoryTotals[categoryName] =
              (categoryTotals[categoryName] ?? 0) + t.amount;
        });

    return categoryTotals;
  }

  // Budget checking
  Future<void> _checkBudget(TransactionModel transaction) async {
    if (transaction.type != AppConstants.typeExpense) return;

    final categoryBudgets = _budgets.where(
      (b) => b.categoryId == transaction.categoryId && b.isActive,
    );

    for (var budget in categoryBudgets) {
      final spent = _transactions
          .where((t) => t.categoryId == transaction.categoryId)
          .where((t) => t.type == AppConstants.typeExpense)
          .where((t) => t.date.isAfter(budget.startDate))
          .where((t) => t.date.isBefore(budget.endDate))
          .fold(0.0, (sum, t) => sum + t.amount);

      final percentage = (spent / budget.amount * 100).round();

      if (percentage >= 90) {
        final category = getCategory(transaction.categoryId);
        await _notificationService.showBudgetAlert(
          categoryName: category?.name ?? 'Unknown',
          percentage: percentage.toDouble(),
        );
      }
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    await _db.clearAllData();
    await loadData();
  }
}
