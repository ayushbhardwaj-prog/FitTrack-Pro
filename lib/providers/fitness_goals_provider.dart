import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fitness_goals.dart';

class FitnessGoalsProvider extends ChangeNotifier {
  static const storageKey = 'fitness_goals_v1';

  FitnessGoals _goals = const FitnessGoals();
  FitnessGoals get goals => _goals;
  bool isLoading = true;

  FitnessGoalsProvider() {
    load();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(storageKey);
      if (saved != null) {
        final parsed = FitnessGoals.fromJson(
          jsonDecode(saved) as Map<String, dynamic>,
        );
        _goals = _validated(parsed);
      }
    } on Object {
      // Keep defaults if a saved settings value cannot be read.
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> save(FitnessGoals goals) async {
    final safeGoals = _validated(goals);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(safeGoals.toJson()));
    _goals = safeGoals;
    notifyListeners();
  }

  FitnessGoals _validated(FitnessGoals value) => FitnessGoals(
    dailyCalories: value.dailyCalories.clamp(50, 10000).toInt(),
    dailyWorkoutMinutes: value.dailyWorkoutMinutes.clamp(5, 300).toInt(),
    weeklyWorkoutDays: value.weeklyWorkoutDays.clamp(1, 7).toInt(),
  );
}
