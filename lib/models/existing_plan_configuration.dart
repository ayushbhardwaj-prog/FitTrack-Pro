import '../data/workout_templates.dart';
import 'workout_preferences.dart';

/// Saved configuration for the explicit template workflow. It is intentionally
/// independent of the Quick Plan WorkoutPreferences record.
class ExistingPlanConfiguration {
  final String? selectedTemplateId;
  final ExperienceLevel experienceLevel;
  final AvailableEquipment equipment;
  final SessionDuration sessionDuration;
  final TrainingIntensity trainingIntensity;
  final CardioPreference cardioPreference;
  final PrimaryMuscleFocus primaryMuscleFocus;
  final ExercisePreference exercisePreference;
  final WorkoutLocation workoutLocation;

  const ExistingPlanConfiguration({
    this.selectedTemplateId,
    this.experienceLevel = ExperienceLevel.beginner,
    this.equipment = AvailableEquipment.fullGym,
    this.sessionDuration = SessionDuration.fortyFiveMinutes,
    this.trainingIntensity = TrainingIntensity.moderate,
    this.cardioPreference = CardioPreference.low,
    this.primaryMuscleFocus = PrimaryMuscleFocus.balanced,
    this.exercisePreference = ExercisePreference.mixed,
    this.workoutLocation = WorkoutLocation.commercialGym,
  });

  factory ExistingPlanConfiguration.forTemplate(WorkoutTemplate template) =>
      ExistingPlanConfiguration(
        selectedTemplateId: template.id,
        experienceLevel: template.levels.first,
        equipment: template.equipment ?? AvailableEquipment.fullGym,
        sessionDuration: template.days >= 6
            ? SessionDuration.sixtyMinutes
            : SessionDuration.fortyFiveMinutes,
        workoutLocation: template.category == WorkoutTemplateCategory.limitedEquipment
            ? WorkoutLocation.home
            : WorkoutLocation.commercialGym,
      );

  ExistingPlanConfiguration copyWith({
    String? selectedTemplateId,
    bool clearSelectedTemplate = false,
    ExperienceLevel? experienceLevel,
    AvailableEquipment? equipment,
    SessionDuration? sessionDuration,
    TrainingIntensity? trainingIntensity,
    CardioPreference? cardioPreference,
    PrimaryMuscleFocus? primaryMuscleFocus,
    ExercisePreference? exercisePreference,
    WorkoutLocation? workoutLocation,
  }) => ExistingPlanConfiguration(
        selectedTemplateId: clearSelectedTemplate
            ? null
            : (selectedTemplateId ?? this.selectedTemplateId),
        experienceLevel: experienceLevel ?? this.experienceLevel,
        equipment: equipment ?? this.equipment,
        sessionDuration: sessionDuration ?? this.sessionDuration,
        trainingIntensity: trainingIntensity ?? this.trainingIntensity,
        cardioPreference: cardioPreference ?? this.cardioPreference,
        primaryMuscleFocus: primaryMuscleFocus ?? this.primaryMuscleFocus,
        exercisePreference: exercisePreference ?? this.exercisePreference,
        workoutLocation: workoutLocation ?? this.workoutLocation,
      );

  Map<String, dynamic> toJson() => {
        'selectedTemplateId': selectedTemplateId,
        'experienceLevel': experienceLevel.name,
        'equipment': equipment.name,
        'sessionDuration': sessionDuration.name,
        'trainingIntensity': trainingIntensity.name,
        'cardioPreference': cardioPreference.name,
        'primaryMuscleFocus': primaryMuscleFocus.name,
        'exercisePreference': exercisePreference.name,
        'workoutLocation': workoutLocation.name,
      };

  factory ExistingPlanConfiguration.fromJson(Map<String, dynamic> json) =>
      ExistingPlanConfiguration(
        selectedTemplateId: json['selectedTemplateId'] as String?,
        experienceLevel: _enumValue(ExperienceLevel.values, json['experienceLevel'], ExperienceLevel.beginner),
        equipment: _enumValue(AvailableEquipment.values, json['equipment'], AvailableEquipment.fullGym),
        sessionDuration: _enumValue(SessionDuration.values, json['sessionDuration'], SessionDuration.fortyFiveMinutes),
        trainingIntensity: _enumValue(TrainingIntensity.values, json['trainingIntensity'], TrainingIntensity.moderate),
        cardioPreference: _enumValue(CardioPreference.values, json['cardioPreference'], CardioPreference.low),
        primaryMuscleFocus: _enumValue(PrimaryMuscleFocus.values, json['primaryMuscleFocus'], PrimaryMuscleFocus.balanced),
        exercisePreference: _enumValue(ExercisePreference.values, json['exercisePreference'], ExercisePreference.mixed),
        workoutLocation: _enumValue(WorkoutLocation.values, json['workoutLocation'], WorkoutLocation.commercialGym),
      );

  static T _enumValue<T extends Enum>(List<T> values, Object? stored, T fallback) =>
      values.firstWhere((value) => value.name == stored, orElse: () => fallback);
}
