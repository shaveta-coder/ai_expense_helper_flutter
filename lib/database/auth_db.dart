import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AuthDB {
  AuthDB._privateConstructor();
  static final AuthDB instance = AuthDB._privateConstructor();
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'auth.db');
    return await openDatabase(path, version: 1, onCreate: _createTable);
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        name     TEXT    NOT NULL,
        email    TEXT    NOT NULL UNIQUE,
        password TEXT    NOT NULL
      )
    ''');
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await database;
    final existing = await db.query('users',
        where: 'email = ?', whereArgs: [email.toLowerCase().trim()]);
    if (existing.isNotEmpty) return 'An account with this email already exists.';
    await db.insert('users', {
      'name': name.trim(),
      'email': email.toLowerCase().trim(),
      'password': _hashPassword(password),
    });
    return null;
  }

  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    final db = await database;
    final results = await db.query('users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.toLowerCase().trim(), _hashPassword(password)]);
    if (results.isNotEmpty) return results.first;
    return null;
  }

  /// Check if email exists. Returns user name if found, null if not.
  Future<String?> findEmail(String email) async {
    final db = await database;
    final results = await db.query('users',
        where: 'email = ?', whereArgs: [email.toLowerCase().trim()]);
    if (results.isNotEmpty) return results.first['name'] as String;
    return null;
  }

  /// Reset password for a given email.
  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final db = await database;
    await db.update(
      'users',
      {'password': _hashPassword(newPassword)},
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
  }
}
