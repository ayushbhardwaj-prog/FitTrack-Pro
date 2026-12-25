import '../data/exercise_data.dart';
import '../data/workout_templates.dart';
import '../models/workout_plan.dart';
import '../models/workout_preferences.dart';
import '../models/existing_plan_configuration.dart';

enum _Split { fullBody, upper, lower, push, pull, legs }

/// Deterministically builds a seven-day plan from preferences and tagged
/// exercise templates. It has no dependency on UI or completed sessions.
class WorkoutRecommendationEngine {
  const WorkoutRecommendationEngine();

  WorkoutPlan generateForTemplate(String templateId, ExistingPlanConfiguration configuration) {
    final template = workoutTemplates.firstWhere(
      (item) => item.id == templateId,
      orElse: () => throw ArgumentError('The selected workout template is no longer available.'),
    );
    if (configuration.selectedTemplateId != template.id) {
      throw ArgumentError('Select this template before generating its plan.');
    }
    final preferences = WorkoutPreferences(
      fitnessGoal: template.goals.first,
      experienceLevel: configuration.experienceLevel,
      trainingDays: switch (template.days) {
        3 => TrainingFrequency.threeDays,
        4 => TrainingFrequency.fourDays,
        5 => TrainingFrequency.fiveDays,
        6 => TrainingFrequency.sixDays,
        _ => throw ArgumentError('The selected template has an unsupported weekly frequency.'),
      },
      equipment: configuration.equipment,
      sessionDuration: configuration.sessionDuration,
      trainingStyle: TrainingStyle.automatic,
      primaryMuscleFocus: configuration.primaryMuscleFocus,
      trainingIntensity: configuration.trainingIntensity,
      cardioPreference: configuration.cardioPreference,
      workoutLocation: configuration.workoutLocation,
      exercisePreference: configuration.exercisePreference,
      selectedTemplateId: template.id,
      planCreationMode: PlanCreationMode.chooseExistingPlan,
    );
    final incompatibility = templateIncompatibilityReason(template, preferences);
    if (incompatibility != null) {
      throw ArgumentError('This configuration is incompatible with ${template.name}: $incompatibility. Adjust the configuration to continue.');
    }
    return generate(preferences);
  }

  bool isTemplateCompatible(WorkoutTemplate template, WorkoutPreferences preferences) => template.supports(preferences);

  String? templateIncompatibilityReason(WorkoutTemplate template, WorkoutPreferences preferences) {
    if (isTemplateCompatible(template, preferences)) return null;
    final reasons = <String>[];
    if (template.days != preferences.trainingDays.daysPerWeek) {
      reasons.add('Set training frequency to ${template.days} days per week');
    }
    if (!template.goals.contains(preferences.fitnessGoal)) {
      reasons.add('Choose a supported fitness goal: ${template.goals.map((goal) => goal.label).join(', ')}');
    }
    if (!template.levels.contains(preferences.experienceLevel)) {
      reasons.add('This template suits ${template.levels.map((level) => level.label).join(' or ')} level');
    }
    if (preferences.trainingStyle != TrainingStyle.automatic && preferences.trainingStyle != template.style) {
      reasons.add('Set training style to ${template.style.label} or Automatic');
    }
    if (template.equipment != null && preferences.equipment != AvailableEquipment.fullGym && preferences.equipment != template.equipment && !(template.equipment == AvailableEquipment.bodyweightOnly && preferences.equipment == AvailableEquipment.dumbbellsOnly)) {
      reasons.add('Change available equipment to ${template.equipment!.label}');
    }
    return reasons.isEmpty ? 'This template does not match your current preferences.' : reasons.join(' · ');
  }

  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  WorkoutPlan generate(WorkoutPreferences preferences) {
    final chosen = _chooseTemplate(preferences);
    final exercisePreferences = chosen.equipment == null || chosen.equipment == preferences.equipment
        ? preferences
        : preferences.copyWith(equipment: chosen.equipment);
    final trainingSchedule = chosen.schedule;
    final days = <PlannedWorkoutDay>[];

    for (var index = 0; index < _weekdays.length; index++) {
      final title = trainingSchedule[index];
      if (title == 'Rest') {
        days.add(PlannedWorkoutDay(
          dayName: _weekdays[index],
          title: 'Rest & Recovery',
          exercises: const [],
          estimatedDurationMinutes: 0,
          isRestDay: true,
        ));
        continue;
      }

      final templates = _selectExercises(_groupsForTitle(title), exercisePreferences, trainingDayIndex: index);
      final exercises = templates.map((template) => _prescribe(template, exercisePreferences)).toList();
      while (exercises.length > 1 &&
          _estimateDuration(exercises) > preferences.sessionDuration.minutes) {
        exercises.removeLast();
      }
      days.add(PlannedWorkoutDay(
        dayName: _weekdays[index],
        title: title,
        exercises: exercises,
        estimatedDurationMinutes: _estimateDuration(exercises),
        muscleGroups: exercises.map((exercise) => exercise.muscleGroup).toSet().toList(),
      ));
    }

    return WorkoutPlan(
      title: '${chosen.name} Plan',
      preferences: preferences,
      days: days,
    );
  }

  WorkoutTemplate _chooseTemplate(WorkoutPreferences p) {
    if (p.selectedTemplateId != null) {
      final selected = workoutTemplates.firstWhere((t) => t.id == p.selectedTemplateId, orElse: () => throw ArgumentError('The selected workout template is no longer available.'));
      if (!isTemplateCompatible(selected, p)) {
        final suggestions = workoutTemplates.where((t) => t.supports(p)).take(3).map((t) => t.name).join(', ');
        throw ArgumentError('"${selected.name}" is incompatible. ${templateIncompatibilityReason(selected, p)}. Compatible choices: ${suggestions.isEmpty ? 'Automatic recommendation' : suggestions}.');
      }
      return selected;
    }
    final compatible = workoutTemplates.where((t) => t.supports(p)).toList();
    if (compatible.isNotEmpty) {
      compatible.sort((a,b) => _templateScore(b,p).compareTo(_templateScore(a,p)));
      return compatible.first;
    }
    // Keep every legacy preference combination generatable; select a frequency/equipment/style match
    // and let goal/experience influence exercise prescriptions.
    final fallback = workoutTemplates.where((t) => t.days == p.trainingDays.daysPerWeek && (p.equipment == AvailableEquipment.fullGym || t.equipment == null || t.equipment == p.equipment || (t.equipment == AvailableEquipment.bodyweightOnly && p.equipment == AvailableEquipment.dumbbellsOnly)) && (p.trainingStyle == TrainingStyle.automatic || t.style == p.trainingStyle)).toList();
    if (fallback.isEmpty) throw ArgumentError('No template matches this frequency, equipment and training style. Choose Automatic style or another frequency.');
    fallback.sort((a,b) => _templateScore(b,p).compareTo(_templateScore(a,p)));
    return fallback.first;
  }

  int _templateScore(WorkoutTemplate t, WorkoutPreferences p) => (t.goals.contains(p.fitnessGoal) ? 10 : 0) + (t.levels.contains(p.experienceLevel) ? 5 : 0) + (t.category == WorkoutTemplateCategory.limitedEquipment && p.equipment != AvailableEquipment.fullGym ? 2 : 0);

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

  List<ExerciseTemplate> _selectExercises(List<String> groups, WorkoutPreferences preferences, {required int trainingDayIndex}) {
    final compatible = exerciseDatabase.where((template) {
      return groups.contains(template.muscleGroup) && _equipmentMatches(template.equipment, preferences.equipment) && _locationMatches(template, preferences) && _exercisePreferenceMatches(template, preferences);
    }).toList();
    final targetCount = _targetExerciseCount(preferences);
    final selected = <ExerciseTemplate>[];
    final selectedNames = <String>{};

    // Take one movement per target group before filling a second slot, which
    // keeps full-body and upper-body sessions balanced.
    final orderedGroups = _focusGroups(groups, preferences.primaryMuscleFocus);
    for (var groupIndex = 0; groupIndex < orderedGroups.length; groupIndex++) {
      final group = orderedGroups[groupIndex];
      final candidates = compatible.where((item) => item.muscleGroup == group).toList()
        ..sort((a, b) => _compareExercise(a, b, preferences));
      if (candidates.isNotEmpty && selected.length < targetCount) {
        final candidate = candidates[(trainingDayIndex + groupIndex) % candidates.length];
        selected.add(candidate);
        selectedNames.add(candidate.name);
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

  bool _locationMatches(ExerciseTemplate e, WorkoutPreferences p) => p.workoutLocation != WorkoutLocation.home || e.canPerformAtHome;
  bool _exercisePreferenceMatches(ExerciseTemplate e, WorkoutPreferences p) {
    if (p.exercisePreference == ExercisePreference.mixed) return true;
    final preferred = p.exercisePreference == ExercisePreference.machines
        ? {ExerciseEquipment.machine, ExerciseEquipment.cable}
        : {ExerciseEquipment.barbell, ExerciseEquipment.dumbbell, ExerciseEquipment.bodyweight};
    return preferred.contains(e.equipment) || e.equipment == ExerciseEquipment.bodyweight;
  }

  List<String> _focusGroups(List<String> groups, PrimaryMuscleFocus focus) {
    final selected = switch (focus) { PrimaryMuscleFocus.balanced => null, PrimaryMuscleFocus.chest => 'Chest', PrimaryMuscleFocus.back => 'Back', PrimaryMuscleFocus.legs => 'Legs', PrimaryMuscleFocus.arms => 'Biceps', PrimaryMuscleFocus.shoulders => 'Shoulders', PrimaryMuscleFocus.core => 'Core' };
    if (selected == null) return groups;
    final related = focus == PrimaryMuscleFocus.arms ? ['Biceps','Triceps'] : [selected];
    return [...related.where(groups.contains), ...groups.where((g) => !related.contains(g))];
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
        return ['Legs', 'Glutes', 'Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Forearms', 'Core'];
      case _Split.upper:
        return ['Chest', 'Back', 'Shoulders', 'Biceps', 'Triceps', 'Forearms', 'Core'];
      case _Split.lower:
      case _Split.legs:
        return ['Legs', 'Glutes', 'Core'];
      case _Split.push:
        return ['Chest', 'Shoulders', 'Triceps', 'Core'];
      case _Split.pull:
        return ['Back', 'Biceps', 'Forearms', 'Core'];
    }
  }

  List<String> _groupsForTitle(String title) {
    final t = title.toLowerCase();
    final groups = <String>[];
    if (t.contains('full') || t.contains('strength') || t.contains('conditioning') || t.contains('fitness') || t.contains('squat')) groups.addAll(['Legs','Glutes','Chest','Back','Shoulders','Biceps','Triceps','Forearms','Core']);
    if (t.contains('upper') || t.contains('torso') || t.contains('chest') || t.contains('bench') || t.contains('push')) groups.addAll(['Chest','Back','Shoulders','Biceps','Triceps','Forearms','Core']);
    if (t.contains('lower') || t.contains('limb') || t.contains('leg') || t.contains('deadlift')) groups.addAll(['Legs','Glutes','Core']);
    if (t.contains('pull') || t.contains('back')) groups.addAll(['Back','Biceps','Forearms','Core']);
    if (t.contains('arm') || t.contains('shoulder')) groups.addAll(['Shoulders','Biceps','Triceps']);
    return groups.toSet().toList();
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
    final focus = preferences.primaryMuscleFocus;
    if ((focus == PrimaryMuscleFocus.chest && exercise.muscleGroup == 'Chest') ||
        (focus == PrimaryMuscleFocus.back && exercise.muscleGroup == 'Back') ||
        (focus == PrimaryMuscleFocus.legs && exercise.muscleGroup == 'Legs') ||
        (focus == PrimaryMuscleFocus.arms && (exercise.muscleGroup == 'Biceps' || exercise.muscleGroup == 'Triceps')) ||
        (focus == PrimaryMuscleFocus.shoulders && exercise.muscleGroup == 'Shoulders') ||
        (focus == PrimaryMuscleFocus.core && exercise.muscleGroup == 'Core')) score += 12;
    if (preferences.cardioPreference == CardioPreference.none && exercise.isConditioning) score -= 20;
    if (preferences.cardioPreference == CardioPreference.moderate && exercise.isConditioning) score += 4;
    if (preferences.cardioPreference == CardioPreference.high && exercise.isConditioning) score += 8;
    if (preferences.exercisePreference == ExercisePreference.machines && (exercise.equipment == ExerciseEquipment.machine || exercise.equipment == ExerciseEquipment.cable)) score += 7;
    if (preferences.exercisePreference == ExercisePreference.freeWeights && (exercise.equipment == ExerciseEquipment.barbell || exercise.equipment == ExerciseEquipment.dumbbell || exercise.equipment == ExerciseEquipment.kettlebell)) score += 7;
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

    late int sets;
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

    if (preferences.trainingIntensity == TrainingIntensity.light && sets > 2) sets--;
    if (preferences.trainingIntensity == TrainingIntensity.high && sets < 4 && experience != ExperienceLevel.beginner) sets++;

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
      'push-up', 'lunge', 'goblet', 'romanian', 'dip', 'step-up', 'hip thrust', 'swing',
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
