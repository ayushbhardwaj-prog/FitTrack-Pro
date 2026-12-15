enum ExerciseEquipment { unknown, barbell, dumbbell, machine, cable, bodyweight }

class ExerciseTemplate {
  final String name;
  final String muscleGroup;
  final List<String> workoutTypes;
  final ExerciseEquipment equipment;

  const ExerciseTemplate({
    required this.name,
    required this.muscleGroup,
    required this.workoutTypes,
    this.equipment = ExerciseEquipment.unknown,
  });
}
const List<ExerciseTemplate> exerciseDatabase = [

  // =========================
  // CHEST
  // =========================

  ExerciseTemplate(
    name: "Bench Press",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Incline Bench Press",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Decline Bench Press",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Flat Dumbbell Press",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Incline Dumbbell Press",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Chest Press Machine",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Cable Fly",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Pec Deck",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Chest", "Push"],
  ),
  ExerciseTemplate(
    name: "Dips",
    muscleGroup: "Chest",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Chest", "Push"],
  ),

  // =========================
  // BACK
  // =========================

  ExerciseTemplate(
    name: "Wide Grip Lat Pulldown",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Close Grip Lat Pulldown",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Seated Cable Row",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Chest Supported Row",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "T-Bar Row",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Barbell Row",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "One Arm Dumbbell Row",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Deadlift",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Back", "Pull"],
  ),
  ExerciseTemplate(
    name: "Pull-ups",
    muscleGroup: "Back",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Back", "Pull"],
  ),

  // =========================
  // SHOULDERS
  // =========================

  ExerciseTemplate(
    name: "Shoulder Press",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Machine Shoulder Press",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Arnold Press",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Lateral Raise",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Cable Lateral Raise",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Rear Delt Fly",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Shoulders", "Push"],
  ),
  ExerciseTemplate(
    name: "Face Pull",
    muscleGroup: "Shoulders",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Shoulders", "Pull"],
  ),

  // =========================
  // BICEPS
  // =========================

  ExerciseTemplate(
    name: "Barbell Curl",
    muscleGroup: "Biceps",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Arms", "Pull"],
  ),
  ExerciseTemplate(
    name: "EZ Bar Curl",
    muscleGroup: "Biceps",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Arms", "Pull"],
  ),
  ExerciseTemplate(
    name: "Hammer Curl",
    muscleGroup: "Biceps",
    equipment: ExerciseEquipment.dumbbell,
    workoutTypes: ["Arms", "Pull"],
  ),
  ExerciseTemplate(
    name: "Dumbbell Overhead Triceps Extension",
    muscleGroup: "Triceps",
    workoutTypes: ["Arms", "Push"],
    equipment: ExerciseEquipment.dumbbell,
  ),
  ExerciseTemplate(
    name: "Preacher Curl",
    muscleGroup: "Biceps",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Arms", "Pull"],
  ),
  ExerciseTemplate(
    name: "Cable Curl",
    muscleGroup: "Biceps",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Arms", "Pull"],
  ),

  // =========================
  // TRICEPS
  // =========================

  ExerciseTemplate(
    name: "Rope Pushdown",
    muscleGroup: "Triceps",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Arms", "Push"],
  ),
  ExerciseTemplate(
    name: "Straight Bar Pushdown",
    muscleGroup: "Triceps",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Arms", "Push"],
  ),
  ExerciseTemplate(
    name: "Overhead Rope Extension",
    muscleGroup: "Triceps",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Arms", "Push"],
  ),
  ExerciseTemplate(
    name: "Skull Crushers",
    muscleGroup: "Triceps",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Arms", "Push"],
  ),
  ExerciseTemplate(
    name: "Close Grip Bench Press",
    muscleGroup: "Triceps",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Arms", "Push"],
  ),

  // =========================
  // LEGS
  // =========================

  ExerciseTemplate(
    name: "Squat",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Dumbbell Goblet Squat",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.dumbbell,
  ),
  ExerciseTemplate(
    name: "Dumbbell Romanian Deadlift",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.dumbbell,
  ),
  ExerciseTemplate(
    name: "Dumbbell Calf Raise",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.dumbbell,
  ),
  ExerciseTemplate(
    name: "Hack Squat",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Leg Press",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Romanian Deadlift",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.barbell,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Leg Extension",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Seated Leg Curl",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Legs"],
  ),
  ExerciseTemplate(
    name: "Standing Calf Raise",
    muscleGroup: "Legs",
    equipment: ExerciseEquipment.machine,
    workoutTypes: ["Legs"],
  ),

  // =========================
  // CORE
  // =========================

  ExerciseTemplate(
    name: "Crunch",
    muscleGroup: "Core",
    equipment: ExerciseEquipment.bodyweight,
    workoutTypes: ["Core"],
  ),
  ExerciseTemplate(
    name: "Cable Crunch",
    muscleGroup: "Core",
    equipment: ExerciseEquipment.cable,
    workoutTypes: ["Core"],
  ),
  ExerciseTemplate(
    name: "Plank",
    muscleGroup: "Core",
    equipment: ExerciseEquipment.bodyweight,
    workoutTypes: ["Core"],
  ),
  ExerciseTemplate(
    name: "Push-up",
    muscleGroup: "Chest",
    workoutTypes: ["Chest", "Push"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Diamond Push-up",
    muscleGroup: "Triceps",
    workoutTypes: ["Arms", "Push"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Pike Push-up",
    muscleGroup: "Shoulders",
    workoutTypes: ["Shoulders", "Push"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Bodyweight Squat",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Reverse Lunge",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Glute Bridge",
    muscleGroup: "Legs",
    workoutTypes: ["Legs"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Superman",
    muscleGroup: "Back",
    workoutTypes: ["Back", "Pull"],
    equipment: ExerciseEquipment.bodyweight,
  ),
  ExerciseTemplate(
    name: "Mountain Climbers",
    muscleGroup: "Core",
    workoutTypes: ["Core", "Cardio"],
    equipment: ExerciseEquipment.bodyweight,
  ),
];
