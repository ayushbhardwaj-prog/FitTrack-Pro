enum FitnessGoal { buildMuscle, loseFat, buildStrength, generalFitness }

enum ExperienceLevel { beginner, intermediate, advanced }

enum TrainingFrequency { threeDays, fourDays, fiveDays, sixDays }

enum AvailableEquipment { fullGym, dumbbellsOnly, bodyweightOnly }

enum SessionDuration { thirtyMinutes, fortyFiveMinutes, sixtyMinutes, ninetyMinutes }
enum TrainingStyle { automatic, fullBody, upperLower, pushPullLegs, arnoldSplit, broSplit, torsoLimbs }
enum PrimaryMuscleFocus { balanced, chest, back, legs, arms, shoulders, core }
enum TrainingIntensity { light, moderate, high }
enum CardioPreference { none, low, moderate, high }
enum WorkoutLocation { commercialGym, homeGym, home }
enum ExercisePreference { machines, freeWeights, mixed }
enum PlanCreationMode { quickPlan, chooseExistingPlan }

extension FitnessGoalLabel on FitnessGoal {
  String get label => switch (this) {
        FitnessGoal.buildMuscle => 'Build Muscle',
        FitnessGoal.loseFat => 'Lose Fat',
        FitnessGoal.buildStrength => 'Build Strength',
        FitnessGoal.generalFitness => 'General Fitness',
      };
}

extension ExperienceLevelLabel on ExperienceLevel {
  String get label => switch (this) {
        ExperienceLevel.beginner => 'Beginner',
        ExperienceLevel.intermediate => 'Intermediate',
        ExperienceLevel.advanced => 'Advanced',
      };
}

extension TrainingFrequencyLabel on TrainingFrequency {
  String get label => switch (this) {
        TrainingFrequency.threeDays => '3 days per week',
        TrainingFrequency.fourDays => '4 days per week',
        TrainingFrequency.fiveDays => '5 days per week',
        TrainingFrequency.sixDays => '6 days per week',
      };

  int get daysPerWeek => switch (this) {
        TrainingFrequency.threeDays => 3,
        TrainingFrequency.fourDays => 4,
        TrainingFrequency.fiveDays => 5,
        TrainingFrequency.sixDays => 6,
      };
}

extension AvailableEquipmentLabel on AvailableEquipment {
  String get label => switch (this) {
        AvailableEquipment.fullGym => 'Full Gym',
        AvailableEquipment.dumbbellsOnly => 'Dumbbells Only',
        AvailableEquipment.bodyweightOnly => 'Bodyweight Only',
      };
}

extension SessionDurationLabel on SessionDuration {
  String get label => switch (this) {
        SessionDuration.thirtyMinutes => '30 minutes',
        SessionDuration.fortyFiveMinutes => '45 minutes',
        SessionDuration.sixtyMinutes => '60 minutes',
        SessionDuration.ninetyMinutes => '90 minutes',
      };

  int get minutes => switch (this) {
        SessionDuration.thirtyMinutes => 30,
        SessionDuration.fortyFiveMinutes => 45,
        SessionDuration.sixtyMinutes => 60,
        SessionDuration.ninetyMinutes => 90,
      };
}

extension TrainingStyleLabel on TrainingStyle { String get label => switch(this) { TrainingStyle.automatic=>'Automatic', TrainingStyle.fullBody=>'Full Body', TrainingStyle.upperLower=>'Upper / Lower', TrainingStyle.pushPullLegs=>'Push / Pull / Legs', TrainingStyle.arnoldSplit=>'Arnold Split', TrainingStyle.broSplit=>'Bro Split', TrainingStyle.torsoLimbs=>'Torso / Limbs' }; }
extension PrimaryMuscleFocusLabel on PrimaryMuscleFocus { String get label => switch(this) { PrimaryMuscleFocus.balanced=>'Balanced', PrimaryMuscleFocus.chest=>'Chest', PrimaryMuscleFocus.back=>'Back', PrimaryMuscleFocus.legs=>'Legs', PrimaryMuscleFocus.arms=>'Arms', PrimaryMuscleFocus.shoulders=>'Shoulders', PrimaryMuscleFocus.core=>'Core' }; }
extension TrainingIntensityLabel on TrainingIntensity { String get label => switch(this) { TrainingIntensity.light=>'Light', TrainingIntensity.moderate=>'Moderate', TrainingIntensity.high=>'High' }; }
extension CardioPreferenceLabel on CardioPreference { String get label => switch(this) { CardioPreference.none=>'None', CardioPreference.low=>'Low', CardioPreference.moderate=>'Moderate', CardioPreference.high=>'High' }; }
extension WorkoutLocationLabel on WorkoutLocation { String get label => switch(this) { WorkoutLocation.commercialGym=>'Commercial Gym', WorkoutLocation.homeGym=>'Home Gym', WorkoutLocation.home=>'Home' }; }
extension ExercisePreferenceLabel on ExercisePreference { String get label => switch(this) { ExercisePreference.machines=>'Machines', ExercisePreference.freeWeights=>'Free Weights', ExercisePreference.mixed=>'Mixed' }; }

/// Type-safe inputs for future workout plan generation.
class WorkoutPreferences {
  final FitnessGoal fitnessGoal;
  final ExperienceLevel experienceLevel;
  final TrainingFrequency trainingDays;
  final AvailableEquipment equipment;
  final SessionDuration sessionDuration;
  final TrainingStyle trainingStyle;
  final PrimaryMuscleFocus primaryMuscleFocus;
  final TrainingIntensity trainingIntensity;
  final CardioPreference cardioPreference;
  final WorkoutLocation workoutLocation;
  final ExercisePreference exercisePreference;
  final String? selectedTemplateId;
  final PlanCreationMode planCreationMode;

  const WorkoutPreferences({
    this.fitnessGoal = FitnessGoal.generalFitness,
    this.experienceLevel = ExperienceLevel.beginner,
    this.trainingDays = TrainingFrequency.threeDays,
    this.equipment = AvailableEquipment.fullGym,
    this.sessionDuration = SessionDuration.fortyFiveMinutes,
    this.trainingStyle = TrainingStyle.automatic,
    this.primaryMuscleFocus = PrimaryMuscleFocus.balanced,
    this.trainingIntensity = TrainingIntensity.moderate,
    this.cardioPreference = CardioPreference.low,
    this.workoutLocation = WorkoutLocation.commercialGym,
    this.exercisePreference = ExercisePreference.mixed,
    this.selectedTemplateId,
    this.planCreationMode = PlanCreationMode.quickPlan,
  });

  WorkoutPreferences copyWith({
    FitnessGoal? fitnessGoal,
    ExperienceLevel? experienceLevel,
    TrainingFrequency? trainingDays,
    AvailableEquipment? equipment,
    SessionDuration? sessionDuration,
    TrainingStyle? trainingStyle, PrimaryMuscleFocus? primaryMuscleFocus,
    TrainingIntensity? trainingIntensity, CardioPreference? cardioPreference,
    WorkoutLocation? workoutLocation, ExercisePreference? exercisePreference,
    String? selectedTemplateId, bool clearSelectedTemplate = false,
    PlanCreationMode? planCreationMode,
  }) {
    return WorkoutPreferences(
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      trainingDays: trainingDays ?? this.trainingDays,
      equipment: equipment ?? this.equipment,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      trainingStyle: trainingStyle ?? this.trainingStyle,
      primaryMuscleFocus: primaryMuscleFocus ?? this.primaryMuscleFocus,
      trainingIntensity: trainingIntensity ?? this.trainingIntensity,
      cardioPreference: cardioPreference ?? this.cardioPreference,
      workoutLocation: workoutLocation ?? this.workoutLocation,
      exercisePreference: exercisePreference ?? this.exercisePreference,
      selectedTemplateId: clearSelectedTemplate ? null : (selectedTemplateId ?? this.selectedTemplateId),
      planCreationMode: planCreationMode ?? this.planCreationMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'fitnessGoal': fitnessGoal.name,
        'experienceLevel': experienceLevel.name,
        'trainingDays': trainingDays.name,
        'equipment': equipment.name,
        'sessionDuration': sessionDuration.name,
        'trainingStyle': trainingStyle.name, 'primaryMuscleFocus': primaryMuscleFocus.name,
        'trainingIntensity': trainingIntensity.name, 'cardioPreference': cardioPreference.name,
        'workoutLocation': workoutLocation.name, 'exercisePreference': exercisePreference.name,
        'selectedTemplateId': selectedTemplateId,
        'planCreationMode': planCreationMode.name,
      };

  factory WorkoutPreferences.fromJson(Map<String, dynamic> json) {
    return WorkoutPreferences(
      fitnessGoal: _enumValue(FitnessGoal.values, json['fitnessGoal'], FitnessGoal.generalFitness),
      experienceLevel: _enumValue(ExperienceLevel.values, json['experienceLevel'], ExperienceLevel.beginner),
      trainingDays: _enumValue(TrainingFrequency.values, json['trainingDays'], TrainingFrequency.threeDays),
      equipment: _enumValue(AvailableEquipment.values, json['equipment'], AvailableEquipment.fullGym),
      sessionDuration: _enumValue(SessionDuration.values, json['sessionDuration'], SessionDuration.fortyFiveMinutes),
      trainingStyle: _enumValue(TrainingStyle.values, json['trainingStyle'], TrainingStyle.automatic),
      primaryMuscleFocus: _enumValue(PrimaryMuscleFocus.values, json['primaryMuscleFocus'], PrimaryMuscleFocus.balanced),
      trainingIntensity: _enumValue(TrainingIntensity.values, json['trainingIntensity'], TrainingIntensity.moderate),
      cardioPreference: _enumValue(CardioPreference.values, json['cardioPreference'], CardioPreference.low),
      workoutLocation: _enumValue(WorkoutLocation.values, json['workoutLocation'], WorkoutLocation.commercialGym),
      exercisePreference: _enumValue(ExercisePreference.values, json['exercisePreference'], ExercisePreference.mixed),
      selectedTemplateId: json['selectedTemplateId'] as String?,
      planCreationMode: _enumValue(PlanCreationMode.values, json['planCreationMode'], PlanCreationMode.quickPlan),
    );
  }

  static T _enumValue<T extends Enum>(List<T> values, Object? stored, T fallback) {
    return values.firstWhere(
      (value) => value.name == stored,
      orElse: () => fallback,
    );
  }
}
