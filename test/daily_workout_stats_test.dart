import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_pro/models/daily_workout_stats.dart';
import 'package:fittrack_pro/models/exercise.dart';
import 'package:fittrack_pro/models/exercise_set.dart';
import 'package:fittrack_pro/models/workout_session.dart';

void main() {
  group('DailyWorkoutStats', () {
    final now = DateTime(2026, 12, 15, 12);

    test('returns zeroes with no sessions', () {
      final stats = DailyWorkoutStats.fromSessions(
        history: const [],
        activeElapsedSeconds: 0,
        activeCaloriesBurned: 0,
        now: now,
      );

      expect(stats.caloriesBurned, 0);
      expect(stats.setsCompleted, 0);
      expect(stats.exercisesCompleted, 0);
      expect(stats.workoutDurationSeconds, 0);
      expect(stats.workoutsToday, 0);
    });

    test('sums today sessions and excludes yesterday and future dates', () {
      final first = _session(
        date: DateTime(2026, 12, 15),
        durationSeconds: 1800,
        calories: 120,
        exercises: [_exercise([_set(10, 8), _set(12, 8)])],
      );
      final second = _session(
        date: DateTime(2026, 12, 15, 11),
        durationSeconds: 900,
        calories: 75,
        exercises: [_exercise([_set(20, 5)])],
      );
      final yesterday = _session(
        date: DateTime(2026, 12, 14, 23, 59, 59),
        durationSeconds: 7200,
        calories: 500,
        exercises: [_exercise([_set(50, 10)])],
      );
      final futureToday = _session(
        date: DateTime(2026, 12, 15, 12, 1),
        durationSeconds: 60,
        calories: 20,
        exercises: [_exercise([_set(1, 1)])],
      );
      final futureYear = _session(
        date: DateTime(2027, 1, 1),
        durationSeconds: 60,
        calories: 20,
        exercises: [_exercise([_set(1, 1)])],
      );

      final stats = DailyWorkoutStats.fromSessions(
        history: [first, second, yesterday, futureToday, futureYear],
        activeElapsedSeconds: 0,
        activeCaloriesBurned: 0,
        now: now,
      );

      expect(stats.caloriesBurned, 195);
      expect(stats.setsCompleted, 3);
      expect(stats.exercisesCompleted, 2);
      expect(stats.workoutDurationSeconds, 2700);
      expect(stats.workoutsToday, 2);
    });

    test('includes only recorded active sets and live duration and calories', () {
      final active = _session(
        date: DateTime(2026, 12, 15, 9),
        exercises: [_exercise([_set(30, 10)]), _exercise([])],
      );

      final stats = DailyWorkoutStats.fromSessions(
        history: const [],
        activeWorkout: active,
        activeElapsedSeconds: 125,
        activeCaloriesBurned: 16,
        now: now,
      );

      expect(stats.caloriesBurned, 16);
      expect(stats.setsCompleted, 1);
      expect(stats.exercisesCompleted, 1);
      expect(stats.workoutDurationSeconds, 125);
      expect(stats.workoutsToday, 1);
    });

    test('does not count a partially performed planned exercise as complete', () {
      final active = _session(
        date: DateTime(2026, 12, 15, 9),
        exercises: [_exercise([_set(30, 10)]), _exercise([])],
      );
      final stats = DailyWorkoutStats.fromSessions(
        history: const [],
        activeWorkout: active,
        activeElapsedSeconds: 60,
        activeCaloriesBurned: 8,
        activeExercisesCompleted: 0,
        now: now,
      );

      expect(stats.setsCompleted, 1);
      expect(stats.exercisesCompleted, 0);
    });

    test('does not double count an active session already in history', () {
      final workout = _session(
        date: DateTime(2026, 12, 15, 9),
        durationSeconds: 300,
        calories: 40,
        exercises: [_exercise([_set(30, 10)])],
      );
      final stats = DailyWorkoutStats.fromSessions(
        history: [workout],
        activeWorkout: workout,
        activeElapsedSeconds: 300,
        activeCaloriesBurned: 40,
        now: now,
      );

      expect(stats.caloriesBurned, 40);
      expect(stats.setsCompleted, 1);
      expect(stats.exercisesCompleted, 1);
      expect(stats.workoutDurationSeconds, 300);
      expect(stats.workoutsToday, 1);
    });

    test('preserves actual set and completed exercise counts for planned sessions', () {
      final earlyEnded = _session(
        date: DateTime(2026, 12, 15, 8),
        durationSeconds: 1200,
        calories: 100,
        exercises: [
          _exercise([_set(40, 10), _set(40, 9)]),
          _exercise([_set(25, 8)]),
        ],
      )..completedExerciseCount = 1;

      final normallyCompleted = _session(
        date: DateTime(2026, 12, 15, 10),
        durationSeconds: 1800,
        calories: 150,
        exercises: [
          _exercise([_set(50, 8), _set(50, 8)]),
          _exercise([_set(20, 12)]),
        ],
      )..completedExerciseCount = 2;

      final stats = DailyWorkoutStats.fromSessions(
        history: [earlyEnded, normallyCompleted],
        activeElapsedSeconds: 0,
        activeCaloriesBurned: 0,
        now: now,
      );

      expect(stats.setsCompleted, 6);
      expect(stats.exercisesCompleted, 3);
      expect(stats.caloriesBurned, 250);
      expect(stats.workoutDurationSeconds, 3000);
      expect(stats.workoutsToday, 2);
    });

    test('date filter handles month and year boundaries at local midnight', () {
      final janFirst = DateTime(2027, 1, 1);
      expect(DailyWorkoutStats.isDateToday(janFirst, now: janFirst), isTrue);
      expect(
        DailyWorkoutStats.isDateToday(DateTime(2026, 12, 31, 23, 59), now: janFirst),
        isFalse,
      );
      expect(
        DailyWorkoutStats.isDateToday(DateTime(2027, 1, 1, 0, 1), now: janFirst),
        isFalse,
      );
    });
  });
}

WorkoutSession _session({
  required DateTime date,
  int durationSeconds = 0,
  int calories = 0,
  List<Exercise> exercises = const [],
}) {
  return WorkoutSession(
    day: 'Chest',
    date: date,
    startTime: date,
    endTime: durationSeconds == 0 ? null : date.add(Duration(seconds: durationSeconds)),
    exercises: exercises,
    caloriesBurned: calories,
    completed: true,
  );
}

Exercise _exercise(List<ExerciseSet> sets) =>
    Exercise(workoutDay: 'Chest', name: 'Bench Press', sets: sets);

ExerciseSet _set(double weight, int reps) => ExerciseSet(weight: weight, reps: reps);
