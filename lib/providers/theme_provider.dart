import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themeModeKey = 'themeMode';
  static const _legacyDarkModeKey = 'darkMode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  ThemeProvider() {
    loadTheme();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final storedMode = prefs.getString(_themeModeKey);
    if (storedMode != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == storedMode,
        orElse: () => ThemeMode.system,
      );
    } else if (prefs.containsKey(_legacyDarkModeKey)) {
      // Migrate the original boolean preference without changing its meaning.
      _themeMode = prefs.getBool(_legacyDarkModeKey) == true
          ? ThemeMode.dark
          : ThemeMode.light;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
    // Keep this value available for older app versions that still read it.
    await prefs.setBool(_legacyDarkModeKey, mode == ThemeMode.dark);
  }

  Future<void> toggleTheme(bool value) =>
      setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
}
