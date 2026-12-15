import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_pro/data/exercise_data.dart';
import 'package:fittrack_pro/models/workout_plan.dart';
import 'package:fittrack_pro/models/workout_preferences.dart';
import 'package:fittrack_pro/services/workout_recommendation_engine.dart';

void main() {
  const engine = WorkoutRecommendationEngine();

  test('all preference combinations produce valid, equipment-compatible weeks', () {
    for (final goal in FitnessGoal.values) {
      for (final level in ExperienceLevel.values) {
        for (final frequency in TrainingFrequency.values) {
          for (final equipment in AvailableEquipment.values) {
            for (final duration in SessionDuration.values) {
              final preferences = WorkoutPreferences(
                fitnessGoal: goal,
                experienceLevel: level,
                trainingDays: frequency,
                equipment: equipment,
                sessionDuration: duration,
              );
              final plan = engine.generate(preferences);

              expect(plan.days, hasLength(7));
              expect(plan.trainingDayCount, frequency.daysPerWeek);
              expect(plan.days.where((day) => day.isRestDay), hasLength(7 - frequency.daysPerWeek));

              for (final day in plan.days.where((day) => !day.isRestDay)) {
                expect(day.exercises, isNotEmpty);
                expect(day.estimatedDurationMinutes, lessThanOrEqualTo(duration.minutes));
                expect(day.exercises.map((exercise) => exercise.name).toSet(), hasLength(day.exercises.length));
                for (final exercise in day.exercises) {
                  expect(exercise.targetSets, greaterThan(0));
                  expect(exercise.targetReps, isNotEmpty);
                  expect(exercise.restSeconds, greaterThan(0));

                  final template = exerciseDatabase.firstWhere((item) => item.name == exercise.name);
                  expect(template.equipment, isNot(ExerciseEquipment.unknown));
                  if (equipment == AvailableEquipment.dumbbellsOnly) {
                    expect(template.equipment, anyOf(ExerciseEquipment.dumbbell, ExerciseEquipment.bodyweight));
                  } else if (equipment == AvailableEquipment.bodyweightOnly) {
                    expect(template.equipment, ExerciseEquipment.bodyweight);
                  }
                }
              }

              final repeated = engine.generate(preferences);
              expect(_signature(repeated), _signature(plan));
            }
          }
        }
      }
    }
  });

  test('repeated split days include a recovery day between sessions', () {
    for (final frequency in TrainingFrequency.values) {
      final plan = engine.generate(WorkoutPreferences(trainingDays: frequency));
      final previousIndexByTitle = <String, int>{};
      for (final entry in plan.days.asMap().entries) {
        final day = entry.value;
        if (day.isRestDay) continue;
        final previousIndex = previousIndexByTitle[day.title];
        if (previousIndex != null) {
          expect(entry.key - previousIndex, greaterThanOrEqualTo(2));
        }
        previousIndexByTitle[day.title] = entry.key;
      }
    }
  });
}

List<String> _signature(WorkoutPlan plan) => plan.days
    .map((day) => '${day.dayName}:${day.title}:${day.exercises.map((exercise) => exercise.name).join(',')}')
    .toList();
