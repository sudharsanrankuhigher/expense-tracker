import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:expense_tracker/app/app.locator.dart';
import 'package:expense_tracker/models/transaction_model.dart';
import 'package:expense_tracker/services/database_service.dart';

class SyncService {
  final _dbService = locator<DatabaseService>();
  String? _userId;
  StreamSubscription? _budgetSubscription;
  StreamSubscription? _transactionsSubscription;

  // Retrieve current user UID from Firebase Auth to scope Firestore documents
  Future<String> get userId async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _userId = currentUser.uid;
      // Proactively cache user ID locally for offline restarts
      await _dbService.saveSetting('user_id', _userId!);
      return _userId!;
    }

    // Fallback cache logic
    final cachedUid = await _dbService.getSetting('user_id');
    if (cachedUid != null && cachedUid.isNotEmpty) {
      _userId = cachedUid;
      return _userId!;
    }

    throw Exception('No authenticated user found for Firestore sync.');
  }

  // Cancel real-time listeners and clear cached session user ID on logout
  void cancelSubscriptions() {
    _budgetSubscription?.cancel();
    _budgetSubscription = null;
    _transactionsSubscription?.cancel();
    _transactionsSubscription = null;
    _userId = null;
  }

  // Get Reference to the user's transactions collection in Firestore
  Future<CollectionReference<Map<String, dynamic>>>
      get _transactionsCollection async {
    final uid = await userId;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  // Start two-way real-time synchronization
  Future<void> startSync(Function() onDataChanged) async {
    // Prevent multiple subscriptions
    cancelSubscriptions();

    final uid = await userId;

    // 1. Listen for real-time changes to the monthly budget
    _budgetSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .snapshots()
        .listen((docSnapshot) async {
      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        if (data != null && data.containsKey('monthly_budget')) {
          final remoteBudget = (data['monthly_budget'] as num).toDouble();
          final localBudgetStr = await _dbService.getSetting('monthly_budget');
          final localBudget =
              localBudgetStr != null ? double.tryParse(localBudgetStr) : null;

          if (localBudget != remoteBudget) {
            await _dbService.saveSetting(
                'monthly_budget', remoteBudget.toString());
            onDataChanged();
          }
        }
      }
    }, onError: (error) {
      print('Error listening to budget updates: $error');
      print(
          'Please check your Firestore rules to ensure the user has permission to read their document under users/\$uid');
    });

    // 2. Listen to real-time changes in transactions collection
    final collection = await _transactionsCollection;
    _transactionsSubscription = collection.snapshots().listen((snapshot) async {
      bool localChangesMade = false;

      for (var change in snapshot.docChanges) {
        final doc = change.doc;
        final data = doc.data();
        if (data == null) continue;

        final firebaseId = doc.id;

        if (change.type == DocumentChangeType.added ||
            change.type == DocumentChangeType.modified) {
          // Construct TransactionModel from Firestore data
          final transaction = TransactionModel(
            firebaseId: firebaseId,
            title: data['title'] as String? ?? '',
            amount: (data['amount'] as num? ?? 0).toDouble(),
            type: data['type'] as String? ?? 'expense',
            category: data['category'] as String? ?? '',
            date: DateTime.tryParse(data['date'] as String? ?? '') ??
                DateTime.now(),
            note: data['note'] as String?,
            createdAt: DateTime.tryParse(data['createdAt'] as String? ?? '') ??
                DateTime.now(),
          );

          // Check if it already exists locally
          final existing = await _dbService.query(
            'transactions',
            where: 'firebase_id = ?',
            whereArgs: [firebaseId],
          );

          if (existing.isEmpty) {
            // Insert new record into SQLite
            await _dbService.insert('transactions', transaction.toMap());
            localChangesMade = true;
          } else {
            // Check if updates are needed (avoid redundant writes by comparing values)
            final localTx = TransactionModel.fromMap(existing.first);
            if (localTx.title != transaction.title ||
                localTx.amount != transaction.amount ||
                localTx.type != transaction.type ||
                localTx.category != transaction.category ||
                localTx.date.toIso8601String() !=
                    transaction.date.toIso8601String() ||
                localTx.note != transaction.note ||
                localTx.createdAt.toIso8601String() !=
                    transaction.createdAt.toIso8601String()) {
              await _dbService.update(
                'transactions',
                transaction.toMap(),
                where: 'firebase_id = ?',
                whereArgs: [firebaseId],
              );
              localChangesMade = true;
            }
          }
        } else if (change.type == DocumentChangeType.removed) {
          // Delete from SQLite if it exists locally
          final existing = await _dbService.query(
            'transactions',
            where: 'firebase_id = ?',
            whereArgs: [firebaseId],
          );

          if (existing.isNotEmpty) {
            final localId = existing.first['id'] as int;
            await _dbService.delete(
              'transactions',
              where: 'id = ?',
              whereArgs: [localId],
            );
            localChangesMade = true;
          }
        }
      }

      // Notify repository/UI if SQLite database was updated
      if (localChangesMade) {
        onDataChanged();
      }
    }, onError: (error) {
      print('Error listening to transactions updates: $error');
      print(
          'Please check your Firestore rules to ensure the user has permission to read their collection under users/\$uid/transactions');
    });
  }

  // Upload/Sync local budget change to Firestore
  Future<void> syncBudget(double budget) async {
    try {
      final uid = await userId;
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'monthly_budget': budget,
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error syncing budget to Firestore: $e');
    }
  }

  // Upload/Sync local add/update transaction to Firestore
  Future<void> saveTransaction(TransactionModel transaction) async {
    try {
      if (transaction.firebaseId == null) return;
      final collection = await _transactionsCollection;

      // We map directly to Firestore format (matching TransactionModel properties)
      await collection.doc(transaction.firebaseId).set({
        'title': transaction.title,
        'amount': transaction.amount,
        'type': transaction.type,
        'category': transaction.category,
        'date': transaction.date.toIso8601String(),
        'note': transaction.note,
        'createdAt': transaction.createdAt.toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error saving transaction to Firestore: $e');
    }
  }

  // Delete transaction from Firestore
  Future<void> deleteTransaction(String firebaseId) async {
    try {
      final collection = await _transactionsCollection;
      await collection.doc(firebaseId).delete();
    } catch (e) {
      print('Error deleting transaction from Firestore: $e');
    }
  }
}
