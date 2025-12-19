import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminSettingsProvider with ChangeNotifier {
  static const _lowStockKey = 'pref_low_stock_alert';
  static const _autoRestockKey = 'pref_auto_restock_prompt';
  static const _darkModeKey = 'pref_admin_dark_mode';

  bool _lowStockAlert = true;
  bool _autoRestockSuggestion = true;
  bool _useDarkMode = false;
  bool _isLoading = true;

  bool get lowStockAlert => _lowStockAlert;
  bool get autoRestockSuggestion => _autoRestockSuggestion;
  bool get useDarkMode => _useDarkMode;
  bool get isLoading => _isLoading;

  AdminSettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _lowStockAlert = prefs.getBool(_lowStockKey) ?? true;
    _autoRestockSuggestion = prefs.getBool(_autoRestockKey) ?? true;
    _useDarkMode = prefs.getBool(_darkModeKey) ?? false;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleLowStockAlert(bool value) async {
    _lowStockAlert = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lowStockKey, value);
  }

  Future<void> toggleAutoRestock(bool value) async {
    _autoRestockSuggestion = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoRestockKey, value);
  }

  Future<void> toggleDarkMode(bool value) async {
    _useDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }
}


