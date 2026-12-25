import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_preferences.dart';
import '../models/existing_plan_configuration.dart';
import '../data/workout_templates.dart';

class WorkoutPlannerProvider extends ChangeNotifier {
  static const _preferencesKey = 'workout_planner_preferences';
  static const _existingPlanKey = 'existing_plan_configuration_v1';

  WorkoutPreferences _preferences = const WorkoutPreferences();
  ExistingPlanConfiguration _existingPlanConfiguration = const ExistingPlanConfiguration();
  bool _isLoading = true;

  WorkoutPreferences get preferences => _preferences;
  ExistingPlanConfiguration get existingPlanConfiguration => _existingPlanConfiguration;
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
      final existingStored = prefs.getString(_existingPlanKey);
      if (existingStored != null) {
        final decoded = jsonDecode(existingStored);
        if (decoded is Map<String, dynamic>) {
          _existingPlanConfiguration = ExistingPlanConfiguration.fromJson(decoded);
        }
      } else if (_preferences.planCreationMode == PlanCreationMode.chooseExistingPlan &&
          _preferences.selectedTemplateId != null) {
        WorkoutTemplate? oldSelection;
        for (final template in workoutTemplates) {
          if (template.id == _preferences.selectedTemplateId) {
            oldSelection = template;
            break;
          }
        }
        if (oldSelection != null) {
          _existingPlanConfiguration = ExistingPlanConfiguration.forTemplate(oldSelection).copyWith(
            experienceLevel: _preferences.experienceLevel,
            equipment: _preferences.equipment,
            sessionDuration: _preferences.sessionDuration,
            trainingIntensity: _preferences.trainingIntensity,
            cardioPreference: _preferences.cardioPreference,
            primaryMuscleFocus: _preferences.primaryMuscleFocus,
            exercisePreference: _preferences.exercisePreference,
            workoutLocation: _preferences.workoutLocation,
          );
          await prefs.setString(_existingPlanKey, jsonEncode(_existingPlanConfiguration.toJson()));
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

  Future<void> updateExistingPlanConfiguration(ExistingPlanConfiguration configuration) async {
    _existingPlanConfiguration = configuration;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_existingPlanKey, jsonEncode(configuration.toJson()));
  }
}
