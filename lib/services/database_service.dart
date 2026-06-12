import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDatabase();
    return _db!;
  }

  Future<Database> initDatabase() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'expense_tracker.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        // Create transactions table
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            firebase_id TEXT UNIQUE,
            title TEXT,
            amount REAL,
            type TEXT,
            category TEXT,
            date TEXT,
            note TEXT,
            createdAt TEXT
          )
        ''');

        // Create settings table for budget and other configurations
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');

        // Insert default monthly budget
        await db.insert('settings', {
          'key': 'monthly_budget',
          'value': '50000.0', // Default budget
        });
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.execute(
                'ALTER TABLE transactions ADD COLUMN firebase_id TEXT UNIQUE');
          } catch (e) {
            print('Error executing migration: $e');
          }
        }
      },
    );
  }

  // Generic CRUD helpers
  Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
    String? orderBy,
  }) async {
    final db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
  }

  Future<int> insert(String table, Map<String, dynamic> values) async {
    final db = await database;
    return await db.insert(
      table,
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> update(
    String table,
    Map<String, dynamic> values, {
    required String where,
    required List<dynamic> whereArgs,
  }) async {
    final db = await database;
    return await db.update(
      table,
      values,
      where: where,
      whereArgs: whereArgs,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> delete(
    String table, {
    required String where,
    required List<dynamic> whereArgs,
  }) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  // Specific settings queries
  Future<String?> getSetting(String key) async {
    final results = await query(
      'settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (results.isNotEmpty) {
      return results.first['value'] as String?;
    }
    return null;
  }

  Future<void> saveSetting(String key, String value) async {
    await insert('settings', {
      'key': key,
      'value': value,
    });
  }

  // Clear local tables and re-insert the default budget setting
  Future<void> clearLocalData() async {
    final db = await database;
    await db.delete('transactions');
    await db.delete('settings');

    // Insert default monthly budget
    await db.insert('settings', {
      'key': 'monthly_budget',
      'value': '50000.0',
    });
  }
}
