import 'workout_session.dart';

class WorkoutActivitySummary {
  WorkoutActivitySummary(Iterable<WorkoutSession> source)
    : sessions = source.toList() {
    var calories = 0;
    var duration = 0;
    var sets = 0;
    var volume = 0.0;
    var completedCount = 0;
    var partialCount = 0;
    var durationCount = 0;
    final allDays = <DateTime>{};
    final completedDays = <DateTime>{};
    for (final session in sessions) {
      calories += session.caloriesBurned < 0 ? 0 : session.caloriesBurned;
      sets += session.totalSets;
      volume += session.totalVolume;
      final end = session.endTime;
      if (end != null) {
        final seconds = end.difference(session.startTime).inSeconds;
        if (seconds > 0) {
          duration += seconds;
          durationCount++;
        }
      }
      final day = localDay(session.date);
      allDays.add(day);
      if (isFullyCompleted(session)) {
        completedCount++;
        completedDays.add(day);
      } else {
        partialCount++;
      }
    }
    totalCalories = calories;
    totalDurationSeconds = duration;
    totalSets = sets;
    totalVolume = volume;
    completedWorkouts = completedCount;
    partialWorkouts = partialCount;
    workoutsWithDuration = durationCount;
    activeDays = allDays.length;
    completedWorkoutDays = completedDays.length;
  }

  final List<WorkoutSession> sessions;
  late final int totalCalories;
  late final int totalDurationSeconds;
  late final int totalSets;
  late final double totalVolume;
  late final int completedWorkouts;
  late final int partialWorkouts;
  late final int workoutsWithDuration;
  late final int activeDays;
  late final int completedWorkoutDays;

  int get totalWorkouts => sessions.length;
  int get totalDurationMinutes => totalDurationSeconds ~/ 60;
  int get averageDurationMinutes {
    if (workoutsWithDuration == 0) return 0;
    return (totalDurationSeconds / workoutsWithDuration / 60).round();
  }

  static bool isFullyCompleted(WorkoutSession session) =>
      session.completed && !session.endedEarly;

  static DateTime localDay(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static bool isSameLocalDay(DateTime first, DateTime second) =>
      localDay(first) == localDay(second);

  static DateTime startOfWeek(DateTime date) {
    final day = localDay(date);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static bool isInRange(DateTime value, DateTime start, DateTime endExclusive) {
    final day = localDay(value);
    return !day.isBefore(localDay(start)) && day.isBefore(localDay(endExclusive));
  }
}
