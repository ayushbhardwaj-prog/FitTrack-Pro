import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_preferences.dart';

class WorkoutPlannerProvider extends ChangeNotifier {
  static const _preferencesKey = 'workout_planner_preferences';

  WorkoutPreferences _preferences = const WorkoutPreferences();
  bool _isLoading = true;

  WorkoutPreferences get preferences => _preferences;
  bool get isLoading => _isLoading;

  WorkoutPlannerProvider() {
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_preferencesKey);
      if (stored != null) {
        final decoded = jsonDecode(stored);
        if (decoded is Map<String, dynamic>) {
          _preferences = WorkoutPreferences.fromJson(decoded);
        }
      }
    } on FormatException {
      // Keep safe defaults if a stored value is malformed.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePreferences(WorkoutPreferences preferences) async {
    _preferences = preferences;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
  }
}
