// lib/database/db_helper.dart
// ─────────────────────────────────────────────────────────────────────────────
// Singleton SQLite helper.
// Handles: create table, insert, fetch all, delete by id.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

class DBHelper {
  // Singleton pattern — only one DB connection throughout the app
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _database;

  /// Returns the open database, creating it if needed
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Get the device's documents directory path
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expenses.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  /// Create the expenses table on first launch
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        amount      REAL    NOT NULL,
        description TEXT    NOT NULL,
        date        TEXT    NOT NULL,
        category    TEXT    NOT NULL
      )
    ''');
  }

  /// Insert a new expense; returns the new row's id
  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Fetch all expenses, newest first
  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final maps = await db.query('expenses', orderBy: 'date DESC, id DESC');
    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  /// Delete a single expense by its id
  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  /// Delete ALL expenses (used for "Clear All")
  Future<void> clearAll() async {
    final db = await database;
    await db.delete('expenses');
  }
}
