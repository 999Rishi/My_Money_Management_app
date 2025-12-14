import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../models/note_model.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  String? get userId => currentUser?.uid;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== AUTHENTICATION ====================

  // Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await credential.user?.updateDisplayName(name);

      // Create user document in Firestore
      if (credential.user != null) {
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  // Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Delete account
  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user != null) {
      // Delete user data from Firestore
      await deleteAllUserData();
      // Delete auth account
      await user.delete();
    }
  }

  // ==================== FIRESTORE OPERATIONS ====================

  String get _userCollection => 'users/$userId';

  // ========== Transactions ==========

  Future<void> addTransaction(TransactionModel transaction) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/transactions')
        .doc(transaction.id)
        .set(transaction.toJson());
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/transactions')
        .doc(transaction.id)
        .update(transaction.toJson());
  }

  Future<void> deleteTransaction(String id) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/transactions')
        .doc(id)
        .delete();
  }

  Stream<List<TransactionModel>> getTransactionsStream() {
    if (userId == null) return Stream.value([]);
    return _firestore
        .collection('$_userCollection/transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<List<TransactionModel>> getTransactions() async {
    if (userId == null) return [];
    final snapshot = await _firestore
        .collection('$_userCollection/transactions')
        .get();
    return snapshot.docs
        .map((doc) => TransactionModel.fromJson(doc.data()))
        .toList();
  }

  // ========== Categories ==========

  Future<void> addCategory(CategoryModel category) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/categories')
        .doc(category.id)
        .set(category.toJson());
  }

  Future<void> updateCategory(CategoryModel category) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/categories')
        .doc(category.id)
        .update(category.toJson());
  }

  Future<void> deleteCategory(String id) async {
    if (userId == null) return;
    await _firestore.collection('$_userCollection/categories').doc(id).delete();
  }

  Stream<List<CategoryModel>> getCategoriesStream() {
    if (userId == null) return Stream.value([]);
    return _firestore
        .collection('$_userCollection/categories')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<List<CategoryModel>> getCategories() async {
    if (userId == null) return [];
    final snapshot = await _firestore
        .collection('$_userCollection/categories')
        .get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromJson(doc.data()))
        .toList();
  }

  // ========== Budgets ==========

  Future<void> addBudget(BudgetModel budget) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/budgets')
        .doc(budget.id)
        .set(budget.toJson());
  }

  Future<void> updateBudget(BudgetModel budget) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/budgets')
        .doc(budget.id)
        .update(budget.toJson());
  }

  Future<void> deleteBudget(String id) async {
    if (userId == null) return;
    await _firestore.collection('$_userCollection/budgets').doc(id).delete();
  }

  Stream<List<BudgetModel>> getBudgetsStream() {
    if (userId == null) return Stream.value([]);
    return _firestore
        .collection('$_userCollection/budgets')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => BudgetModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<List<BudgetModel>> getBudgets() async {
    if (userId == null) return [];
    final snapshot = await _firestore
        .collection('$_userCollection/budgets')
        .get();
    return snapshot.docs
        .map((doc) => BudgetModel.fromJson(doc.data()))
        .toList();
  }

  // ========== Notes ==========

  Future<void> addNote(NoteModel note) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/notes')
        .doc(note.id)
        .set(note.toJson());
  }

  Future<void> updateNote(NoteModel note) async {
    if (userId == null) return;
    await _firestore
        .collection('$_userCollection/notes')
        .doc(note.id)
        .update(note.toJson());
  }

  Future<void> deleteNote(String id) async {
    if (userId == null) return;
    await _firestore.collection('$_userCollection/notes').doc(id).delete();
  }

  Stream<List<NoteModel>> getNotesStream() {
    if (userId == null) return Stream.value([]);
    return _firestore
        .collection('$_userCollection/notes')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NoteModel.fromJson(doc.data()))
              .toList(),
        );
  }

  Future<List<NoteModel>> getNotes() async {
    if (userId == null) return [];
    final snapshot = await _firestore
        .collection('$_userCollection/notes')
        .get();
    return snapshot.docs.map((doc) => NoteModel.fromJson(doc.data())).toList();
  }

  // ========== User Settings ==========

  Future<void> updateUserSettings(Map<String, dynamic> settings) async {
    if (userId == null) return;
    await _firestore.collection('users').doc(userId).update({
      'settings': settings,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> getUserSettings() async {
    if (userId == null) return null;
    final doc = await _firestore.collection('users').doc(userId).get();
    return doc.data()?['settings'] as Map<String, dynamic>?;
  }

  // ========== Sync Operations ==========

  // Sync local data to Firebase
  Future<void> syncToFirebase({
    required List<TransactionModel> transactions,
    required List<CategoryModel> categories,
    required List<BudgetModel> budgets,
    required List<NoteModel> notes,
  }) async {
    if (userId == null) return;

    final batch = _firestore.batch();

    // Add transactions
    for (var transaction in transactions) {
      batch.set(
        _firestore
            .collection('$_userCollection/transactions')
            .doc(transaction.id),
        transaction.toJson(),
      );
    }

    // Add categories
    for (var category in categories) {
      batch.set(
        _firestore.collection('$_userCollection/categories').doc(category.id),
        category.toJson(),
      );
    }

    // Add budgets
    for (var budget in budgets) {
      batch.set(
        _firestore.collection('$_userCollection/budgets').doc(budget.id),
        budget.toJson(),
      );
    }

    // Add notes
    for (var note in notes) {
      batch.set(
        _firestore.collection('$_userCollection/notes').doc(note.id),
        note.toJson(),
      );
    }

    await batch.commit();
  }

  // Delete all user data
  Future<void> deleteAllUserData() async {
    if (userId == null) return;

    final batch = _firestore.batch();

    // Delete transactions
    final transactions = await _firestore
        .collection('$_userCollection/transactions')
        .get();
    for (var doc in transactions.docs) {
      batch.delete(doc.reference);
    }

    // Delete categories
    final categories = await _firestore
        .collection('$_userCollection/categories')
        .get();
    for (var doc in categories.docs) {
      batch.delete(doc.reference);
    }

    // Delete budgets
    final budgets = await _firestore
        .collection('$_userCollection/budgets')
        .get();
    for (var doc in budgets.docs) {
      batch.delete(doc.reference);
    }

    // Delete notes
    final notes = await _firestore.collection('$_userCollection/notes').get();
    for (var doc in notes.docs) {
      batch.delete(doc.reference);
    }

    // Delete user document
    batch.delete(_firestore.collection('users').doc(userId));

    await batch.commit();
  }

  // Get error message from Firebase exception
  String getErrorMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'weak-password':
          return 'The password is too weak';
        case 'email-already-in-use':
          return 'An account already exists with this email';
        case 'invalid-email':
          return 'Invalid email address';
        case 'user-not-found':
          return 'No account found with this email';
        case 'wrong-password':
          return 'Incorrect password';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later';
        default:
          return e.message ?? 'Authentication failed';
      }
    }
    return e.toString();
  }
}
