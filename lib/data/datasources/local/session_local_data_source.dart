import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/user.dart';

class SessionLocalDataSource {
  static const _userKey = 'current_user';
  static const _isLoggedInKey = 'is_logged_in';

  Future<void> persistUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final sanitizedUser = user.copyWith(password: '');
    await prefs.setString(_userKey, jsonEncode(sanitizedUser.toJson()));
    await prefs.setBool(_isLoggedInKey, true);
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson));
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
    await prefs.setBool(_isLoggedInKey, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }
}

