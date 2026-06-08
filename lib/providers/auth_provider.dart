import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/model.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isOwner => _currentUser?.role == 'owner';

  final DatabaseHelper _db = DatabaseHelper();

  Future<String?> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return 'Please enter both username and password';
    }

    try {
      final user = await _db.login(username, password);

      if (user == null) {
        return 'Invalid username or password';
      }

      if (!user.isActive) {
        return 'Account is deactivated. Contact admin.';
      }

      _currentUser = user;
      await _db.updateLastLogin(
        user.id,
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      notifyListeners();
      return null;
    } catch (e) {
      return 'Login failed: ${e.toString()}';
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
