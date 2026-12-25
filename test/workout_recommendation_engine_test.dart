import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_pro/data/exercise_data.dart';
import 'package:fittrack_pro/data/workout_templates.dart';
import 'package:fittrack_pro/models/existing_plan_configuration.dart';
import 'package:fittrack_pro/models/workout_plan.dart';
import 'package:fittrack_pro/models/workout_preferences.dart';
import 'package:fittrack_pro/services/workout_recommendation_engine.dart';

void main() {
  const engine = WorkoutRecommendationEngine();

  test('catalogue has twenty uniquely identified templates', () {
    expect(workoutTemplates, hasLength(20));
    expect(workoutTemplates.map((t) => t.id).toSet(), hasLength(20));
  });

  test('old saved preference JSON restores defaults for new fields', () {
    final preferences = WorkoutPreferences.fromJson({
      'fitnessGoal': 'buildMuscle', 'experienceLevel': 'beginner',
      'trainingDays': 'threeDays', 'equipment': 'fullGym',
      'sessionDuration': 'fortyFiveMinutes',
    });
    expect(preferences.trainingStyle, TrainingStyle.automatic);
    expect(preferences.primaryMuscleFocus, PrimaryMuscleFocus.balanced);
    expect(preferences.exercisePreference, ExercisePreference.mixed);
    expect(preferences.selectedTemplateId, isNull);
    expect(preferences.planCreationMode, PlanCreationMode.quickPlan);
  });

  test('manual compatible template generates that exact plan', () {
    const preferences = WorkoutPreferences(
      fitnessGoal: FitnessGoal.buildMuscle,
      experienceLevel: ExperienceLevel.beginner,
      trainingDays: TrainingFrequency.threeDays,
      selectedTemplateId: 'mb-beginner-full',
      planCreationMode: PlanCreationMode.chooseExistingPlan,
    );
    final plan = engine.generate(preferences);
    expect(plan.title, 'Beginner Full Body Plan');
    expect(plan.trainingDayCount, 3);
    expect(WorkoutPreferences.fromJson(preferences.toJson()).selectedTemplateId, 'mb-beginner-full');
  });

  test('existing plan configuration is independent and defaults to template schedule', () {
    final arnold = workoutTemplates.firstWhere((template) => template.id == 'mb-arnold');
    final configuration = ExistingPlanConfiguration.forTemplate(arnold);
    final plan = engine.generateForTemplate(arnold.id, configuration);
    expect(plan.title, 'Arnold Split Plan');
    expect(plan.trainingDayCount, 6);
    expect(configuration.experienceLevel, ExperienceLevel.advanced);

    const quickPreferences = WorkoutPreferences(trainingDays: TrainingFrequency.threeDays);
    final originalQuickJson = quickPreferences.toJson();
    final changedExisting = ExistingPlanConfiguration.fromJson(configuration.toJson())
        .copyWith(sessionDuration: SessionDuration.ninetyMinutes);
    expect(changedExisting.sessionDuration, SessionDuration.ninetyMinutes);
    expect(quickPreferences.toJson(), originalQuickJson);
  });

  test('dumbbell template remains limited to dumbbells and bodyweight', () {
    final template = workoutTemplates.firstWhere((item) => item.id == 'lim-dumbbell');
    final config = ExistingPlanConfiguration.forTemplate(template)
        .copyWith(equipment: AvailableEquipment.fullGym);
    final plan = engine.generateForTemplate(template.id, config);
    for (final exercise in plan.days.expand((day) => day.exercises)) {
      final selected = exerciseDatabase.firstWhere((item) => item.name == exercise.name);
      expect(selected.equipment, anyOf(ExerciseEquipment.dumbbell, ExerciseEquipment.bodyweight));
    }
  });

  test('each catalogue entry can be generated through independent template configuration', () {
    for (final template in workoutTemplates) {
      final configuration = ExistingPlanConfiguration.forTemplate(template);
      final plan = engine.generateForTemplate(template.id, configuration);
      expect(plan.title, '${template.name} Plan');
      expect(plan.trainingDayCount, template.days);
    }
  });

  test('manual template conflicts give a compatibility explanation', () {
    expect(
      () => engine.generate(const WorkoutPreferences(selectedTemplateId: 'mb-ppl-6')),
      throwsA(isA<ArgumentError>().having((e) => e.message, 'message', contains('incompatible'))),
    );
  });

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
