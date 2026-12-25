class FitnessGoals {
  const FitnessGoals({
    this.dailyCalories = 500,
    this.dailyWorkoutMinutes = 45,
    this.weeklyWorkoutDays = 3,
  });

  final int dailyCalories;
  final int dailyWorkoutMinutes;
  final int weeklyWorkoutDays;

  Map<String, int> toJson() => {
    'dailyCalories': dailyCalories,
    'dailyWorkoutMinutes': dailyWorkoutMinutes,
    'weeklyWorkoutDays': weeklyWorkoutDays,
  };

  factory FitnessGoals.fromJson(Map<String, dynamic> json) => FitnessGoals(
    dailyCalories: (json['dailyCalories'] as num?)?.toInt() ?? 500,
    dailyWorkoutMinutes: (json['dailyWorkoutMinutes'] as num?)?.toInt() ?? 45,
    weeklyWorkoutDays: (json['weeklyWorkoutDays'] as num?)?.toInt() ?? 3,
  );
}
