import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/model.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isOwner => _currentUser?.role == 'owner';

  final DatabaseHelper _db = DatabaseHelper();

  Future<bool> login(String email, String text) async {
    final user = await _db.getUserByEmail(email.trim());
    if (user != null && user.isActive) {
      _currentUser = user;
      await _db.updateLastLogin(
        user.id,
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
