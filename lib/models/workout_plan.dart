import 'workout_preferences.dart';

class PlannedExercise {
  final String name;
  final String muscleGroup;
  final int targetSets;
  final String targetReps;
  final int restSeconds;
  final String? instructions;

  const PlannedExercise({
    required this.name,
    required this.muscleGroup,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    this.instructions,
  });
}

class PlannedWorkoutDay {
  final String dayName;
  final String title;
  final List<PlannedExercise> exercises;
  final int estimatedDurationMinutes;
  final List<String> muscleGroups;
  final bool isRestDay;

  const PlannedWorkoutDay({
    required this.dayName,
    required this.title,
    required this.exercises,
    required this.estimatedDurationMinutes,
    this.muscleGroups = const [],
    this.isRestDay = false,
  });
}

class WorkoutPlan {
  final String title;
  final WorkoutPreferences preferences;
  final List<PlannedWorkoutDay> days;

  const WorkoutPlan({
    required this.title,
    required this.preferences,
    required this.days,
  });

  int get trainingDayCount => days.where((day) => !day.isRestDay).length;
}
