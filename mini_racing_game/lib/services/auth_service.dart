import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _usersKey = 'racing_game_users';
  static const String _currentUserKey = 'racing_game_current_user';

  static UserModel? _currentUser;

  static UserModel? get currentUser => _currentUser;

  // Initialize service by checking if a user is logged in
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);
    if (userJson != null) {
      _currentUser = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
    }
  }

  // Register a new user
  static Future<bool> register(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersListJson = prefs.getStringList(_usersKey) ?? [];

    // Check if user already exists
    for (final userJson in usersListJson) {
      final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      if (user.email == email) {
        return false; // User already exists
      }
    }

    // Create and save new user
    final newUser = UserModel(email: email, password: password, balance: 100.0);
    usersListJson.add(jsonEncode(newUser.toJson()));
    await prefs.setStringList(_usersKey, usersListJson);
    return true;
  }

  // Login a user
  static Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersListJson = prefs.getStringList(_usersKey) ?? [];

    for (final userJson in usersListJson) {
      final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      if (user.email == email && user.password == password) {
        _currentUser = user;
        await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
        return true;
      }
    }
    return false;
  }

  // Update current user balance in local storage
  static Future<void> updateBalance(double amount) async {
    if (_currentUser == null) return;
    _currentUser!.balance = amount;
    
    final prefs = await SharedPreferences.getInstance();
    
    // Save current user state
    await prefs.setString(_currentUserKey, jsonEncode(_currentUser!.toJson()));
    
    // Update in users database list as well
    final usersListJson = prefs.getStringList(_usersKey) ?? [];
    final updatedList = usersListJson.map((userJson) {
      final user = UserModel.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
      if (user.email == _currentUser!.email) {
        return jsonEncode(_currentUser!.toJson());
      }
      return userJson;
    }).toList();
    await prefs.setStringList(_usersKey, updatedList);
  }

  // Add funds to current user balance (for testing/top-up)
  static Future<void> addFunds(double amount) async {
    if (_currentUser == null) return;
    await updateBalance(_currentUser!.balance + amount);
  }

  // Logout
  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}
