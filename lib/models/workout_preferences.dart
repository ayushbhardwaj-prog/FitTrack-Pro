enum FitnessGoal { buildMuscle, loseFat, buildStrength, generalFitness }

enum ExperienceLevel { beginner, intermediate, advanced }

enum TrainingFrequency { threeDays, fourDays, fiveDays, sixDays }

enum AvailableEquipment { fullGym, dumbbellsOnly, bodyweightOnly }

enum SessionDuration { thirtyMinutes, fortyFiveMinutes, sixtyMinutes, ninetyMinutes }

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

/// Type-safe inputs for future workout plan generation.
class WorkoutPreferences {
  final FitnessGoal fitnessGoal;
  final ExperienceLevel experienceLevel;
  final TrainingFrequency trainingDays;
  final AvailableEquipment equipment;
  final SessionDuration sessionDuration;

  const WorkoutPreferences({
    this.fitnessGoal = FitnessGoal.generalFitness,
    this.experienceLevel = ExperienceLevel.beginner,
    this.trainingDays = TrainingFrequency.threeDays,
    this.equipment = AvailableEquipment.fullGym,
    this.sessionDuration = SessionDuration.fortyFiveMinutes,
  });

  WorkoutPreferences copyWith({
    FitnessGoal? fitnessGoal,
    ExperienceLevel? experienceLevel,
    TrainingFrequency? trainingDays,
    AvailableEquipment? equipment,
    SessionDuration? sessionDuration,
  }) {
    return WorkoutPreferences(
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      trainingDays: trainingDays ?? this.trainingDays,
      equipment: equipment ?? this.equipment,
      sessionDuration: sessionDuration ?? this.sessionDuration,
    );
  }

  Map<String, dynamic> toJson() => {
        'fitnessGoal': fitnessGoal.name,
        'experienceLevel': experienceLevel.name,
        'trainingDays': trainingDays.name,
        'equipment': equipment.name,
        'sessionDuration': sessionDuration.name,
      };

  factory WorkoutPreferences.fromJson(Map<String, dynamic> json) {
    return WorkoutPreferences(
      fitnessGoal: _enumValue(FitnessGoal.values, json['fitnessGoal'], FitnessGoal.generalFitness),
      experienceLevel: _enumValue(ExperienceLevel.values, json['experienceLevel'], ExperienceLevel.beginner),
      trainingDays: _enumValue(TrainingFrequency.values, json['trainingDays'], TrainingFrequency.threeDays),
      equipment: _enumValue(AvailableEquipment.values, json['equipment'], AvailableEquipment.fullGym),
      sessionDuration: _enumValue(SessionDuration.values, json['sessionDuration'], SessionDuration.fortyFiveMinutes),
    );
  }

  static T _enumValue<T extends Enum>(List<T> values, Object? stored, T fallback) {
    return values.firstWhere(
      (value) => value.name == stored,
      orElse: () => fallback,
    );
  }
}
