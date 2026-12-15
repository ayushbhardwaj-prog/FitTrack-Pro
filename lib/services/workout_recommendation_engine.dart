import '../data/exercise_data.dart';
import '../models/workout_plan.dart';
import '../models/workout_preferences.dart';

enum _Split { fullBody, upper, lower, push, pull, legs }

/// Deterministically builds a seven-day plan from preferences and tagged
/// exercise templates. It has no dependency on UI or completed sessions.
class WorkoutRecommendationEngine {
  const WorkoutRecommendationEngine();

  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  WorkoutPlan generate(WorkoutPreferences preferences) {
    final trainingSchedule = _schedule(preferences.trainingDays.daysPerWeek);
    final days = <PlannedWorkoutDay>[];

    for (var index = 0; index < _weekdays.length; index++) {
      final split = trainingSchedule[index];
      if (split == null) {
        days.add(PlannedWorkoutDay(
          dayName: _weekdays[index],
          title: 'Rest & Recovery',
          exercises: const [],
          estimatedDurationMinutes: 0,
          isRestDay: true,
        ));
        continue;
      }

      final templates = _selectExercises(split, preferences);
      final exercises = templates.map((template) => _prescribe(template, preferences)).toList();
      while (exercises.length > 1 &&
          _estimateDuration(exercises) > preferences.sessionDuration.minutes) {
        exercises.removeLast();
      }
      days.add(PlannedWorkoutDay(
        dayName: _weekdays[index],
        title: _splitTitle(split),
        exercises: exercises,
        estimatedDurationMinutes: _estimateDuration(exercises),
        muscleGroups: exercises.map((exercise) => exercise.muscleGroup).toSet().toList(),
      ));
    }

    return WorkoutPlan(
      title: _planTitle(preferences.fitnessGoal),
      preferences: preferences,
      days: days,
    );
  }

  Map<int, _Split?> _schedule(int days) {
    switch (days) {
      case 3:
        return {0: _Split.fullBody, 2: _Split.fullBody, 4: _Split.fullBody};
      case 4:
        return {0: _Split.upper, 1: _Split.lower, 3: _Split.upper, 5: _Split.lower};
      case 5:
        return {0: _Split.push, 1: _Split.pull, 2: _Split.legs, 4: _Split.upper, 5: _Split.lower};
      case 6:
        return {
          0: _Split.push, 1: _Split.pull, 2: _Split.legs,
          3: _Split.push, 4: _Split.pull, 5: _Split.legs,
        };
      default:
        throw ArgumentError.value(days, 'days', 'Expected 3, 4, 5 or 6 training days.');
    }
  }

  List<ExerciseTemplate> _selectExercises(_Split split, WorkoutPreferences preferences) {
    final groups = _groupsFor(split);
    final compatible = exerciseDatabase.where((template) {
      return groups.contains(template.muscleGroup) && _equipmentMatches(template.equipment, preferences.equipment);
    }).toList();
    final targetCount = _targetExerciseCount(preferences);
    final selected = <ExerciseTemplate>[];
    final selectedNames = <String>{};

    // Take one movement per target group before filling a second slot, which
    // keeps full-body and upper-body sessions balanced.
    for (final group in groups) {
      final candidates = compatible.where((item) => item.muscleGroup == group).toList()
        ..sort((a, b) => _compareExercise(a, b, preferences));
      if (candidates.isNotEmpty && selected.length < targetCount) {
        selected.add(candidates.first);
        selectedNames.add(candidates.first.name);
      }
    }

    final remaining = compatible.where((item) => !selectedNames.contains(item.name)).toList()
      ..sort((a, b) => _compareExercise(a, b, preferences));
    for (final template in remaining) {
      if (selected.length >= targetCount) break;
      selected.add(template);
      selectedNames.add(template.name);
    }
    return selected;
  }

  bool _equipmentMatches(ExerciseEquipment exerciseEquipment, AvailableEquipment available) {
    switch (available) {
      case AvailableEquipment.fullGym:
        return exerciseEquipment != ExerciseEquipment.unknown;
      case AvailableEquipment.dumbbellsOnly:
        return exerciseEquipment == ExerciseEquipment.dumbbell || exerciseEquipment == ExerciseEquipment.bodyweight;
      case AvailableEquipment.bodyweightOnly:
        return exerciseEquipment == ExerciseEquipment.bodyweight;
    }
  }

  List<String> _groupsFor(_Split split) {
    switch (split) {
      case _Split.fullBody:
        return ['Legs', 'Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Core'];
      case _Split.upper:
        return ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Core'];
      case _Split.lower:
      case _Split.legs:
        return ['Legs', 'Core'];
      case _Split.push:
        return ['Chest', 'Shoulders', 'Triceps', 'Core'];
      case _Split.pull:
        return ['Back', 'Biceps', 'Core'];
    }
  }

  int _targetExerciseCount(WorkoutPreferences preferences) {
    if (preferences.fitnessGoal == FitnessGoal.buildStrength &&
        preferences.sessionDuration == SessionDuration.thirtyMinutes) {
      return 3;
    }
    final byDuration = switch (preferences.sessionDuration) {
      SessionDuration.thirtyMinutes => const [3, 4, 4],
      SessionDuration.fortyFiveMinutes => const [4, 5, 5],
      SessionDuration.sixtyMinutes => const [5, 6, 7],
      SessionDuration.ninetyMinutes => const [6, 7, 8],
    };
    return byDuration[preferences.experienceLevel.index];
  }

  int _compareExercise(ExerciseTemplate a, ExerciseTemplate b, WorkoutPreferences preferences) {
    final scoreA = _priority(a, preferences);
    final scoreB = _priority(b, preferences);
    final byPriority = scoreB.compareTo(scoreA);
    return byPriority != 0 ? byPriority : a.name.compareTo(b.name);
  }

  int _priority(ExerciseTemplate exercise, WorkoutPreferences preferences) {
    final name = exercise.name.toLowerCase();
    var score = 0;
    if (preferences.fitnessGoal == FitnessGoal.buildStrength) {
      if (const ['bench press', 'squat', 'deadlift', 'shoulder press', 'goblet squat', 'push-up']
          .any(name.contains)) score += 10;
      if (exercise.muscleGroup == 'Chest' || exercise.muscleGroup == 'Back' || exercise.muscleGroup == 'Legs') score += 2;
    } else if (preferences.fitnessGoal == FitnessGoal.buildMuscle) {
      if (exercise.equipment != ExerciseEquipment.bodyweight) score += 1;
    } else if (preferences.fitnessGoal == FitnessGoal.loseFat) {
      if (name.contains('mountain climber') || name.contains('push-up') || name.contains('squat')) score += 3;
    } else {
      if (exercise.muscleGroup == 'Core') score += 2;
      if (exercise.equipment == ExerciseEquipment.bodyweight) score += 1;
    }
    return score;
  }

  PlannedExercise _prescribe(ExerciseTemplate template, WorkoutPreferences preferences) {
    final isCompound = _isCompound(template);
    final experience = preferences.experienceLevel;
    final goal = preferences.fitnessGoal;

    late final int sets;
    late final String reps;
    late final int rest;
    String? instructions;

    if (goal == FitnessGoal.buildStrength && isCompound) {
      final goalSets = switch (experience) {
        ExperienceLevel.beginner => 3,
        ExperienceLevel.intermediate => 4,
        ExperienceLevel.advanced => 5,
      };
      sets = preferences.sessionDuration == SessionDuration.thirtyMinutes ? 3 : goalSets;
      reps = switch (experience) {
        ExperienceLevel.beginner => '5-8',
        ExperienceLevel.intermediate => '4-6',
        ExperienceLevel.advanced => '3-5',
      };
      rest = preferences.sessionDuration == SessionDuration.thirtyMinutes ? 120 : 180;
      instructions = 'Use controlled technique and rest fully between working sets.';
    } else if (goal == FitnessGoal.buildStrength) {
      sets = experience == ExperienceLevel.beginner ? 2 : 3;
      reps = '6-10';
      rest = 120;
      instructions = 'Keep this accessory movement controlled; stop with good form.';
    } else {
      sets = switch (experience) {
        ExperienceLevel.beginner => 2,
        ExperienceLevel.intermediate => 3,
        ExperienceLevel.advanced => preferences.sessionDuration.index < SessionDuration.sixtyMinutes.index ? 3 : 4,
      };
      reps = goal == FitnessGoal.generalFitness && template.muscleGroup == 'Core' ? '10-15 or 30-45 sec' : '8-12';
      rest = goal == FitnessGoal.loseFat ? 60 : 90;
      instructions = switch (goal) {
        FitnessGoal.buildMuscle => 'When all sets reach the top of the rep range with good form, increase resistance gradually.',
        FitnessGoal.loseFat => 'Use a steady pace and prioritize consistent, technically sound repetitions.',
        FitnessGoal.buildStrength => null,
        FitnessGoal.generalFitness => 'Move with control and leave time for recovery between sessions.',
      };
    }

    if (experience == ExperienceLevel.beginner && instructions == null) {
      instructions = 'Focus on learning the movement and maintaining comfortable, controlled form.';
    }
    return PlannedExercise(
      name: template.name,
      muscleGroup: template.muscleGroup,
      targetSets: sets,
      targetReps: reps,
      restSeconds: rest,
      instructions: instructions,
    );
  }

  bool _isCompound(ExerciseTemplate exercise) {
    final name = exercise.name.toLowerCase();
    return const [
      'press', 'squat', 'deadlift', 'row', 'pulldown', 'pull-up',
      'push-up', 'lunge', 'goblet', 'romanian', 'dip',
    ].any(name.contains);
  }

  int _estimateDuration(List<PlannedExercise> exercises) {
    if (exercises.isEmpty) return 0;
    const warmUpMinutes = 5;
    final estimated = warmUpMinutes + exercises.fold<double>(0, (total, exercise) {
      final setWorkAndRest = exercise.targetSets +
          ((exercise.targetSets - 1) * exercise.restSeconds / 60);
      return total + setWorkAndRest;
    });
    return estimated.ceil();
  }

  String _splitTitle(_Split split) => switch (split) {
        _Split.fullBody => 'Full Body',
        _Split.upper => 'Upper Body',
        _Split.lower => 'Lower Body',
        _Split.push => 'Push',
        _Split.pull => 'Pull',
        _Split.legs => 'Legs & Core',
      };

  String _planTitle(FitnessGoal goal) => switch (goal) {
        FitnessGoal.buildMuscle => 'Muscle Building Plan',
        FitnessGoal.loseFat => 'Fat Loss Support Plan',
        FitnessGoal.buildStrength => 'Strength Development Plan',
        FitnessGoal.generalFitness => 'General Fitness Plan',
      };
}
