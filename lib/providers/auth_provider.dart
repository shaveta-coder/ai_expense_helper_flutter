// lib/providers/auth_provider.dart
// ─────────────────────────────────────────────────────────────────────────────
// Manages auth state: current user, login, signup, logout.
// Uses SharedPreferences to persist login session across app restarts.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/auth_db.dart';

class AuthProvider extends ChangeNotifier {
  String? _userName;
  String? _userEmail;
  bool _isLoading = false;

  String? get userName => _userName;
  String? get userEmail => _userEmail;
  bool get isLoggedIn => _userName != null;
  bool get isLoading => _isLoading;

  /// Check if user was already logged in (persisted session)
  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('user_name');
    _userEmail = prefs.getString('user_email');
    notifyListeners();
  }

  /// Sign up a new user
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    final error = await AuthDB.instance.signUp(
      name: name,
      email: email,
      password: password,
    );

    _isLoading = false;
    notifyListeners();
    return error; // null = success
  }

  /// Log in existing user
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    final user = await AuthDB.instance.login(email: email, password: password);

    if (user != null) {
      _userName = user['name'] as String;
      _userEmail = user['email'] as String;

      // Persist session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', _userName!);
      await prefs.setString('user_email', _userEmail!);

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  /// Log out and clear session
  Future<void> logout() async {
    _userName = null;
    _userEmail = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    notifyListeners();
  }
}
