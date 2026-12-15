import 'dart:async';

import 'package:flutter/material.dart';

import '../models/exercise_set.dart';
import '../models/exercise.dart';
import '../models/daily_workout_stats.dart';
import '../models/workout_plan.dart';
import '../models/workout_session.dart';
import '../services/storage_service.dart';
import '../services/cloud_service.dart';

class WorkoutProvider extends ChangeNotifier {
  WorkoutProvider() {
    loadHistory();
  }

  final StorageService storage = StorageService();
  final CloudService cloud = CloudService();

  WorkoutSession? currentWorkout;
  PlannedWorkoutDay? activePlannedWorkoutDay;
  String? activeWorkoutPlanTitle;
  final List<WorkoutSession> history = [];

  Timer? _timer;
  bool _finishingWorkout = false;

  int elapsedSeconds = 0;
  int caloriesBurned = 0;
  int calorieGoal = 500;
  int caloriesPerMinute = 8;

  String workoutIntensity = 'Heavy';
  String? accountEmail;

  bool cloudSyncing = false;
  String? cloudError;

  bool get workoutStarted => currentWorkout != null;
  bool get isPlannedWorkoutInProgress => activePlannedWorkoutDay != null;
  bool get isLoggedIn => cloud.isLoggedIn;
  bool isInitializing = true;

  Future<void> loadHistory() async {
    try {
      await cloud.loadToken();

      if (cloud.isLoggedIn) {
        accountEmail = cloud.accountEmail;
        final tokenAccountScope = cloud.accountScope;
        storage.setAccount(tokenAccountScope);
        if (cloud.restoredFromLegacyToken) {
          await storage.migrateAccount('default', tokenAccountScope);
        }
        try {
          await cloud.currentUser();
          if (cloud.accountScope != tokenAccountScope) {
            await storage.migrateAccount(tokenAccountScope, cloud.accountScope);
          }
          storage.setAccount(cloud.accountScope);
          accountEmail = cloud.accountEmail;
        } on SessionExpiredException {
          accountEmail = null;
          cloudError = 'Your session expired. Please log in again.';
        } on CloudException catch (e) {
          // Keep the saved session and local data available while offline.
          cloudError = e.message;
        }
      } else {
        storage.setAccount('default');
      }

      history.clear();
      history.addAll(await storage.loadHistory());

      if (cloud.isLoggedIn) {
        await syncCloudHistory();
      }
    } catch (e) {
      cloudError = e.toString();
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password) async {
    await cloud.register(email, password);
    await _activateAccount(email);
  }

  Future<void> login(String email, String password) async {
    await cloud.login(email, password);
    await _activateAccount(email);
  }

  Future<void> _activateAccount(String email) async {
    accountEmail = email.trim().toLowerCase();
    storage.setAccount(accountEmail!);

    history.clear();
    history.addAll(await storage.loadHistory());
    notifyListeners();

    await syncCloudHistory();
  }

  Future<void> logout() async {
    await cloud.logout();
    accountEmail = null;

    history.clear();
    storage.setAccount('default');
    history.addAll(await storage.loadHistory());

    notifyListeners();
  }

  Future<void> syncCloudHistory() async {
    if (!cloud.isLoggedIn) return;

    cloudSyncing = true;
    cloudError = null;
    notifyListeners();

    try {
      final pendingDeletes = await storage.loadPendingDeletes();
      for (final id in pendingDeletes.toList()) {
        await cloud.deleteWorkout(id);
        pendingDeletes.remove(id);
        await storage.savePendingDeletes(pendingDeletes);
      }

      final cloudHistory = await cloud.fetchWorkouts();

      // Keep local workouts that are not yet present in the cloud.
      final cloudKeys = cloudHistory.map(_workoutKey).toSet();

      final localOnly = history
          .where((workout) => !cloudKeys.contains(_workoutKey(workout)))
          .toList();

      // Upload local-only workouts.
      for (final workout in localOnly) {
        workout.cloudId = await cloud.uploadWorkout(workout);
        await storage.saveHistory(history);
      }

      // Refresh after uploading so the cloud is the source of truth.
      final refreshed = await cloud.fetchWorkouts();

      history
        ..clear()
        ..addAll(refreshed);

      await storage.saveHistory(history);
    } catch (e) {
      cloudError = e is CloudException ? e.message : e.toString();
      if (!cloud.isLoggedIn) accountEmail = null;
      await storage.saveHistory(history);
    } finally {
      cloudSyncing = false;
      notifyListeners();
    }
  }

  String _workoutKey(WorkoutSession workout) {
    return '${workout.day}_${workout.date.toIso8601String()}';
  }

  void _startTimer() {
    _timer?.cancel();
    elapsedSeconds = 0;
    caloriesBurned = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      caloriesBurned = ((elapsedSeconds / 60) * caloriesPerMinute).round();
      notifyListeners();
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  void setWorkoutIntensity(String intensity) {
    workoutIntensity = intensity;

    switch (intensity) {
      case 'Light':
        caloriesPerMinute = 4;
        break;
      case 'Moderate':
        caloriesPerMinute = 6;
        break;
      default:
        caloriesPerMinute = 8;
    }

    notifyListeners();
  }

  bool startWorkout(String day) {
    if (currentWorkout != null) return false;

    currentWorkout = WorkoutSession(
      day: day,
      date: DateTime.now(),
      startTime: DateTime.now(),
      exercises: [],
      completed: false,
    );

    _startTimer();
    notifyListeners();
    return true;
  }

  bool startPlannedWorkout(PlannedWorkoutDay day, {required String planTitle}) {
    if (day.isRestDay || day.exercises.isEmpty || currentWorkout != null) {
      return false;
    }

    final started = startWorkout('${day.dayName} · ${day.title}');
    if (!started) return false;

    activePlannedWorkoutDay = day;
    activeWorkoutPlanTitle = planTitle;
    currentWorkout!.plannedExerciseCount = day.exercises.length;
    currentWorkout!.plannedSetCount = day.exercises.fold<int>(
      0,
      (total, exercise) => total + exercise.targetSets,
    );
    for (final plannedExercise in day.exercises) {
      currentWorkout!.exercises.add(Exercise(
        workoutDay: plannedExercise.muscleGroup,
        name: plannedExercise.name,
        sets: [],
      ));
    }
    notifyListeners();
    return true;
  }

  void addExercise(Exercise exercise) {
    if (currentWorkout == null) return;
    currentWorkout!.exercises.add(exercise);
    notifyListeners();
  }

  void addSetToExercise(int exerciseIndex, ExerciseSet set) {
    if (currentWorkout == null) return;

    currentWorkout!.exercises[exerciseIndex].sets.add(set);
    notifyListeners();
  }

  void updateSet(int exerciseIndex, int setIndex, ExerciseSet newSet) {
    if (currentWorkout == null) return;

    currentWorkout!.exercises[exerciseIndex].sets[setIndex] = newSet;
    notifyListeners();
  }

  void deleteSet(int exerciseIndex, int setIndex) {
    if (currentWorkout == null) return;

    currentWorkout!.exercises[exerciseIndex].sets.removeAt(setIndex);
    notifyListeners();
  }

  void deleteExercise(int index) {
    if (currentWorkout == null) return;

    currentWorkout!.exercises.removeAt(index);
    notifyListeners();
  }

  Future<void> finishWorkout() async {
    await _finalizeWorkout(endEarly: false);
  }

  Future<bool> endPlannedWorkoutEarly() {
    return _finalizeWorkout(endEarly: true);
  }

  Future<bool> _finalizeWorkout({required bool endEarly}) async {
    final workout = currentWorkout;
    if (workout == null || _finishingWorkout) return false;

    final plannedDay = activePlannedWorkoutDay;
    if (plannedDay != null && !isPlannedWorkoutComplete && !endEarly) return false;
    if (endEarly && plannedDay == null) return false;

    _finishingWorkout = true;
    _stopTimer();
    workout.completed = true;
    workout.endedEarly = plannedDay != null && endEarly && !isPlannedWorkoutComplete;
    workout.completedExerciseCount = plannedDay == null
        ? workout.exercises.where((exercise) => exercise.sets.isNotEmpty).length
        : plannedDay.exercises.asMap().entries.where((entry) {
            return entry.key < workout.exercises.length &&
                workout.exercises[entry.key].sets.length >= entry.value.targetSets;
          }).length;
    workout.endTime ??= DateTime.now();
    workout.caloriesBurned = caloriesBurned;

    try {
      if (!history.contains(workout)) history.insert(0, workout);

      // Always save locally before clearing the active session.
      await saveHistory();

      currentWorkout = null;
      activePlannedWorkoutDay = null;
      activeWorkoutPlanTitle = null;
      elapsedSeconds = 0;
      caloriesBurned = 0;
      notifyListeners();

      // Upload in the background if signed in.
      if (cloud.isLoggedIn) {
        try {
          workout.cloudId = await cloud.uploadWorkout(workout);
          await saveHistory();
          cloudError = null;
        } catch (e) {
          cloudError =
              'Saved locally; cloud upload failed: '
              '${e is CloudException ? e.message : e}';
        }
        notifyListeners();
      }
      return true;
    } finally {
      _finishingWorkout = false;
    }
  }

  bool get isPlannedWorkoutComplete {
    final plannedDay = activePlannedWorkoutDay;
    final workout = currentWorkout;
    if (plannedDay == null || workout == null) return false;
    if (plannedDay.exercises.length != workout.exercises.length) return false;
    for (var index = 0; index < plannedDay.exercises.length; index++) {
      if (workout.exercises[index].sets.length < plannedDay.exercises[index].targetSets) {
        return false;
      }
    }
    return true;
  }

  Future<void> saveHistory() async {
    await storage.saveHistory(history);
  }

  Future<void> deleteWorkout(int index) async {
    final workout = history[index];
    if (workout.cloudId != null) {
      final pending = await storage.loadPendingDeletes();
      pending.add(workout.cloudId!);
      await storage.savePendingDeletes(pending);
    }
    history.remove(workout);
    await saveHistory();
    notifyListeners();
    if (cloud.isLoggedIn) await syncCloudHistory();
  }

  Future<void> clearHistory() async {
    final pending = await storage.loadPendingDeletes();
    pending.addAll(history.map((workout) => workout.cloudId).whereType<int>());
    await storage.savePendingDeletes(pending);
    history.clear();
    await saveHistory();
    notifyListeners();
    if (cloud.isLoggedIn) await syncCloudHistory();
  }

  int get totalExercises => currentWorkout?.exercises.length ?? 0;

  List<WorkoutSession> get workoutHistory => history;

  DailyWorkoutStats get todayStats => DailyWorkoutStats.fromSessions(
        history: history,
        activeWorkout: currentWorkout,
        activeElapsedSeconds: elapsedSeconds,
        activeCaloriesBurned: caloriesBurned,
        activeExercisesCompleted: _activeCompletedExerciseCount,
      );

  int get _activeCompletedExerciseCount {
    final workout = currentWorkout;
    if (workout == null) return 0;

    final plannedDay = activePlannedWorkoutDay;
    if (plannedDay == null) return workout.completedExercises;

    return plannedDay.exercises.asMap().entries.where((entry) {
      return entry.key < workout.exercises.length &&
          workout.exercises[entry.key].sets.length >= entry.value.targetSets;
    }).length;
  }

  int get totalWorkouts => history.length;

  double get totalVolume {
    return history.fold(0, (sum, workout) => sum + workout.totalVolume);
  }

  int get totalSets {
    return history.fold(0, (sum, workout) => sum + workout.totalSets);
  }

  String get formattedTime {
    final hours = elapsedSeconds ~/ 3600;
    final minutes = (elapsedSeconds % 3600) ~/ 60;
    final seconds = elapsedSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  int get remainingCalories =>
      (calorieGoal - caloriesBurned).clamp(0, calorieGoal);

  double get calorieProgress {
    if (calorieGoal == 0) return 0;
    return (caloriesBurned / calorieGoal).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
