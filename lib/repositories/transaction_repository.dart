import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/services/database_service.dart';
import 'package:expense_tracker/services/sync_service.dart';
import 'package:stacked/stacked.dart';

class TransactionRepository with ListenableServiceMixin {
  final _databaseService = locator<DatabaseService>();
  final _syncService = locator<SyncService>();

  List<TransactionModel> _transactions = [];
  double _monthlyBudget = 50000.0;

  List<TransactionModel> get transactions => _transactions;
  double get monthlyBudget => _monthlyBudget;

  TransactionRepository() {
    // Initial fetch
    init();
  }

  Future<void> init() async {
    await fetchTransactions();
    await fetchBudget();

    // Start real-time sync with Firestore
    await _syncService.startSync(() async {
      await fetchTransactions();
      await fetchBudget();
    });
  }

  // Fetch all transactions from the database
  Future<void> fetchTransactions() async {
    try {
      final List<Map<String, dynamic>> maps = await _databaseService.query(
        'transactions',
        orderBy: 'date DESC, id DESC',
      );

      _transactions = maps.map((map) => TransactionModel.fromMap(map)).toList();
      notifyListeners();
    } catch (e) {
      // Handle error (could also set error state or log)
      print('Error fetching transactions: $e');
    }
  }

  // Fetch the monthly budget limit
  Future<void> fetchBudget() async {
    try {
      final budgetStr = await _databaseService.getSetting('monthly_budget');
      if (budgetStr != null) {
        _monthlyBudget = double.tryParse(budgetStr) ?? 50000.0;
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching budget: $e');
    }
  }

  // Add transaction
  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      // Assign a firebaseId if not already present
      final txWithFirebaseId = transaction.firebaseId == null
          ? transaction.copyWith(
              firebaseId:
                  FirebaseFirestore.instance.collection('dummy').doc().id)
          : transaction;

      final id = await _databaseService.insert(
          'transactions', txWithFirebaseId.toMap());
      if (id > 0) {
        final savedTx = txWithFirebaseId.copyWith(id: id);
        await fetchTransactions();

        // Sync to cloud (non-blocking)
        _syncService.saveTransaction(savedTx);
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding transaction: $e');
      return false;
    }
  }

  // Update transaction
  Future<bool> updateTransaction(TransactionModel transaction) async {
    if (transaction.id == null) return false;
    try {
      // Ensure transaction has a firebaseId
      TransactionModel txToUpdate = transaction;
      if (transaction.firebaseId == null) {
        // Find existing firebaseId from DB
        final existing = await _databaseService.query(
          'transactions',
          where: 'id = ?',
          whereArgs: [transaction.id],
        );
        if (existing.isNotEmpty && existing.first['firebase_id'] != null) {
          txToUpdate = transaction.copyWith(
              firebaseId: existing.first['firebase_id'] as String);
        } else {
          txToUpdate = transaction.copyWith(
              firebaseId:
                  FirebaseFirestore.instance.collection('dummy').doc().id);
        }
      }

      final rowsAffected = await _databaseService.update(
        'transactions',
        txToUpdate.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
      if (rowsAffected > 0) {
        await fetchTransactions();

        // Sync to cloud (non-blocking)
        _syncService.saveTransaction(txToUpdate);
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating transaction: $e');
      return false;
    }
  }

  // Delete transaction
  Future<bool> deleteTransaction(int id) async {
    try {
      // Find firebaseId before deleting
      final existing = await _databaseService.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
      String? firebaseId;
      if (existing.isNotEmpty) {
        firebaseId = existing.first['firebase_id'] as String?;
      }

      final rowsAffected = await _databaseService.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rowsAffected > 0) {
        await fetchTransactions();

        // Sync delete to cloud (non-blocking)
        if (firebaseId != null) {
          _syncService.deleteTransaction(firebaseId);
        }
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting transaction: $e');
      return false;
    }
  }

  // Update monthly budget limit
  Future<void> updateMonthlyBudget(double budget) async {
    try {
      await _databaseService.saveSetting('monthly_budget', budget.toString());
      _monthlyBudget = budget;
      notifyListeners();

      // Sync budget to cloud (non-blocking)
      _syncService.syncBudget(budget);
    } catch (e) {
      print('Error updating monthly budget: $e');
    }
  }

  // Clear in-memory cache and local database data
  Future<void> clearData() async {
    try {
      _transactions = [];
      _monthlyBudget = 50000.0;
      notifyListeners();
      await _databaseService.clearLocalData();
    } catch (e) {
      print('Error clearing transaction repository data: $e');
    }
  }
}
