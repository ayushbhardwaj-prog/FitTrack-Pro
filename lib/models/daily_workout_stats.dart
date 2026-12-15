import 'workout_session.dart';

/// Aggregated workout activity for one local calendar day.
class DailyWorkoutStats {
  final int caloriesBurned;
  final int setsCompleted;
  final int exercisesCompleted;
  final int workoutDurationSeconds;
  final int workoutsToday;

  const DailyWorkoutStats({
    required this.caloriesBurned,
    required this.setsCompleted,
    required this.exercisesCompleted,
    required this.workoutDurationSeconds,
    required this.workoutsToday,
  });

  static bool isDateToday(DateTime date, {DateTime? now}) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final sessionDate = date.toLocal();
    final dayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final nextDayStart = DateTime(localNow.year, localNow.month, localNow.day + 1);
    return !sessionDate.isBefore(dayStart) &&
        sessionDate.isBefore(nextDayStart) &&
        !sessionDate.isAfter(localNow);
  }

  factory DailyWorkoutStats.fromSessions({
    required Iterable<WorkoutSession> history,
    WorkoutSession? activeWorkout,
    required int activeElapsedSeconds,
    required int activeCaloriesBurned,
    int? activeExercisesCompleted,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final sessions = history.toList();
    var calories = 0;
    var sets = 0;
    var exercises = 0;
    var durationSeconds = 0;
    var workouts = 0;

    for (final session in sessions) {
      if (!isDateToday(session.date, now: localNow)) continue;

      workouts++;
      calories += session.caloriesBurned;
      sets += session.totalSets;
      exercises += session.completedExercises;

      final endTime = session.endTime;
      if (endTime != null) {
        final duration = endTime.difference(session.startTime).inSeconds;
        if (duration > 0) durationSeconds += duration;
      }
    }

    final isAlreadySaved = activeWorkout != null &&
        sessions.any((session) => identical(session, activeWorkout));
    if (activeWorkout != null &&
        !isAlreadySaved &&
        isDateToday(activeWorkout.date, now: localNow)) {
      workouts++;
      calories += activeCaloriesBurned;
      sets += activeWorkout.totalSets;
      exercises += activeExercisesCompleted ?? activeWorkout.completedExercises;
      if (activeElapsedSeconds > 0) durationSeconds += activeElapsedSeconds;
    }

    return DailyWorkoutStats(
      caloriesBurned: calories,
      setsCompleted: sets,
      exercisesCompleted: exercises,
      workoutDurationSeconds: durationSeconds,
      workoutsToday: workouts,
    );
  }
}
