import '../models/exercise_guide.dart';
import 'exercise_data.dart';
import 'exercise_dataset_guides.dart';

const List<ExerciseGuide> _curatedExerciseGuides = [
  ...openExercisesDatasetGuides,
  ExerciseGuide(exerciseId:'barbell_curl',exerciseName:'Barbell Curl',description:'A standing curl that trains elbow flexion with a stable bar path.',primaryMuscleGroups:['Biceps'],secondaryMuscleGroups:['Forearms'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Stand tall with feet about hip-width apart and hold the bar with an underhand grip.','Keep elbows near your sides and brace your trunk.','Curl the bar toward the lower chest without swinging your torso.','Pause briefly, then lower under control until the elbows are nearly straight.'],breathingInstructions:'Exhale as you curl; inhale as you lower.',commonMistakes:['Swinging the torso to move the bar.','Letting elbows travel far forward.','Dropping the bar quickly at the bottom.'],safetyTips:['Use a load you can control through the full range.','Keep wrists aligned with forearms.'],animationAssetPath:'assets/3d/exercises/barbell_curl.glb',mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['ez_bar_curl','hammer_curl']),
  ExerciseGuide(exerciseId:'ez_bar_curl',exerciseName:'EZ Bar Curl',description:'A curl variation using an angled grip to train the biceps and forearms.',primaryMuscleGroups:['Biceps'],secondaryMuscleGroups:['Forearms'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Hold the angled sections of the bar with palms facing upward.','Stand tall and keep elbows close to the ribs.','Curl smoothly without leaning back.','Lower slowly until the arms are comfortably extended.'],breathingInstructions:'Exhale on the curl and inhale during the controlled lowering phase.',commonMistakes:['Rocking the body to start each rep.','Bending the wrists back.','Cutting the lowering phase short.'],safetyTips:['Avoid painful wrist positions; adjust grip width as needed.','Do not forcefully lock the elbows.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['barbell_curl','hammer_curl']),
  ExerciseGuide(exerciseId:'hammer_curl',exerciseName:'Hammer Curl',description:'A neutral-grip curl that works the biceps and forearm muscles.',primaryMuscleGroups:['Biceps'],secondaryMuscleGroups:['Forearms'],equipmentRequirements:ExerciseEquipment.dumbbell,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Stand or sit tall with a dumbbell in each hand and palms facing inward.','Keep upper arms close to your sides.','Curl the weights toward your shoulders while maintaining the neutral grip.','Lower both weights smoothly to the start position.'],breathingInstructions:'Breathe out while curling and breathe in while lowering.',commonMistakes:['Using momentum or shrugging the shoulders.','Letting elbows drift forward.','Rotating the wrists during the lift.'],safetyTips:['Choose a weight that allows a steady lowering phase.','Keep shoulders relaxed and wrists neutral.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['barbell_curl','ez_bar_curl']),
  ExerciseGuide(exerciseId:'rope_pushdown',exerciseName:'Rope Pushdown',description:'A cable isolation exercise for extending the elbows and training the triceps.',primaryMuscleGroups:['Triceps'],secondaryMuscleGroups:['Forearms'],equipmentRequirements:ExerciseEquipment.cable,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Attach a rope to a high cable and take one end in each hand.','Stand close to the cable with elbows bent and tucked beside your torso.','Push the rope down by straightening the elbows.','Separate the rope ends slightly, then return slowly to the start.'],breathingInstructions:'Exhale as you press down; inhale as the elbows bend on the return.',commonMistakes:['Rocking the body or leaning heavily on the rope.','Allowing the elbows to flare or travel forward.','Using a shortened, rushed range.'],safetyTips:['Keep shoulders comfortable and avoid snapping the elbows straight.','Use a controlled weight that does not pull you off balance.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['dumbbell_overhead_triceps_extension','push_up']),
  ExerciseGuide(exerciseId:'dumbbell_overhead_triceps_extension',exerciseName:'Dumbbell Overhead Triceps Extension',description:'An overhead elbow-extension movement emphasizing the triceps through a comfortable range.',primaryMuscleGroups:['Triceps'],secondaryMuscleGroups:['Shoulders','Core'],equipmentRequirements:ExerciseEquipment.dumbbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.isolation,instructions:['Hold one dumbbell securely with both hands and raise it overhead.','Brace gently and keep ribs stacked over the pelvis.','Bend the elbows to lower the dumbbell behind the head.','Straighten the elbows to raise it without arching the back.'],breathingInstructions:'Inhale as the weight lowers; exhale as you extend the elbows.',commonMistakes:['Flaring the ribs and arching the lower back.','Moving the shoulders excessively instead of bending the elbows.','Lowering beyond a comfortable shoulder range.'],safetyTips:['Use a secure two-handed grip.','Stop if the shoulder or elbow feels painful; reduce range or load.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['rope_pushdown','push_up']),
  ExerciseGuide(exerciseId:'bench_press',exerciseName:'Bench Press',description:'A horizontal press for the chest, with the shoulders and triceps assisting.',primaryMuscleGroups:['Chest'],secondaryMuscleGroups:['Shoulders','Triceps'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Lie on the bench with eyes under the bar and feet firmly planted.','Grip the bar evenly and draw the shoulder blades gently back against the bench.','Unrack with control and position the bar above the mid-chest.','Lower toward the chest while keeping wrists stacked over elbows.','Press upward smoothly until the arms are extended without forceful elbow lockout.'],breathingInstructions:'Inhale and brace while lowering; exhale through the press.',commonMistakes:['Bouncing the bar off the chest.','Allowing wrists to fold back.','Lifting the hips or flaring elbows excessively.'],safetyTips:['Use correctly set safety arms or a competent spotter for challenging loads.','Keep feet planted and stop for sharp shoulder or chest pain.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['incline_dumbbell_press','push_up']),
  ExerciseGuide(exerciseId:'incline_dumbbell_press',exerciseName:'Incline Dumbbell Press',description:'An angled dumbbell press emphasizing the upper chest with shoulder and triceps assistance.',primaryMuscleGroups:['Chest'],secondaryMuscleGroups:['Shoulders','Triceps'],equipmentRequirements:ExerciseEquipment.dumbbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Set the bench to a modest incline and plant both feet.','Start with dumbbells beside the upper chest and wrists aligned over elbows.','Press the weights upward and slightly inward without letting them collide.','Lower slowly until the elbows are near bench level or a comfortable range.'],breathingInstructions:'Inhale as the dumbbells lower; exhale as you press.',commonMistakes:['Setting the bench extremely steep.','Allowing the dumbbells to drift far behind the elbows.','Arching the back to finish repetitions.'],safetyTips:['Use a load you can place down safely.','Keep the range comfortable for your shoulders.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['bench_press','push_up']),
  ExerciseGuide(exerciseId:'cable_fly',exerciseName:'Cable Fly',description:'A chest isolation movement bringing the arms together against cable resistance.',primaryMuscleGroups:['Chest'],secondaryMuscleGroups:['Shoulders'],equipmentRequirements:ExerciseEquipment.cable,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.isolation,instructions:['Set the pulleys around shoulder height and stand centered between them.','Take a small staggered stance and soften the elbows.','Bring the hands together in a wide arc in front of the chest.','Return slowly until you feel a comfortable chest stretch.'],breathingInstructions:'Exhale as the hands come together; inhale as they open.',commonMistakes:['Turning the movement into a press by bending and straightening the elbows.','Letting the shoulders roll forward.','Stretching too far behind the torso.'],safetyTips:['Use light resistance until the movement feels controlled.','Keep a small bend in the elbows throughout.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['bench_press','incline_dumbbell_press']),
  ExerciseGuide(exerciseId:'push_up',exerciseName:'Push-up',description:'A bodyweight horizontal press that also challenges trunk stability.',primaryMuscleGroups:['Chest'],secondaryMuscleGroups:['Shoulders','Triceps','Core'],equipmentRequirements:ExerciseEquipment.bodyweight,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.bodyweight,instructions:['Place hands slightly wider than shoulder-width and extend the legs behind you.','Make a straight line from head through hips to heels.','Bend the elbows to lower the chest toward the floor.','Press the floor away to return while keeping the trunk steady.'],breathingInstructions:'Inhale on the descent and exhale as you press up.',commonMistakes:['Sagging or piking the hips.','Flaring elbows directly sideways.','Moving only the head or stopping well before a controlled range.'],safetyTips:['Use an elevated hand position to scale the movement if needed.','Stop if wrists or shoulders become painful.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['bench_press','incline_dumbbell_press']),
  ExerciseGuide(exerciseId:'wide_grip_lat_pulldown',exerciseName:'Wide Grip Lat Pulldown',description:'A vertical pull using a cable machine to train the lats and upper back.',primaryMuscleGroups:['Back'],secondaryMuscleGroups:['Biceps','Shoulders'],equipmentRequirements:ExerciseEquipment.machine,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.compound,instructions:['Set the thigh pad snugly and take a comfortable overhand grip.','Sit tall and brace lightly with the chest lifted.','Pull the bar toward the upper chest by driving elbows down.','Pause briefly, then let the arms rise under control without losing posture.'],breathingInstructions:'Exhale as the bar comes down; inhale as it returns upward.',commonMistakes:['Pulling the bar behind the neck.','Leaning far back or jerking the torso.','Using hands alone while shoulders shrug upward.'],safetyTips:['Keep the pull in front of the body.','Choose a load that allows a smooth return.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['seated_cable_row','barbell_row']),
  ExerciseGuide(exerciseId:'seated_cable_row',exerciseName:'Seated Cable Row',description:'A horizontal cable pull for the back, with the arms assisting.',primaryMuscleGroups:['Back'],secondaryMuscleGroups:['Biceps','Shoulders'],equipmentRequirements:ExerciseEquipment.cable,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.compound,instructions:['Sit with feet supported and knees softly bent.','Hold the handle and sit tall with a neutral spine.','Pull the handle toward the lower ribs by drawing elbows back.','Return the arms forward slowly without rounding the back.'],breathingInstructions:'Exhale while pulling; inhale during the controlled reach forward.',commonMistakes:['Rounding the lower back to reach farther.','Rocking the torso back and forth.','Shrugging shoulders toward the ears.'],safetyTips:['Keep the spine comfortable and avoid leaning into a deep stretch.','Use smooth cable tension rather than a jerking pull.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['barbell_row','wide_grip_lat_pulldown']),
  ExerciseGuide(exerciseId:'barbell_row',exerciseName:'Barbell Row',description:'A hip-hinged horizontal pull for the back and upper-body pulling muscles.',primaryMuscleGroups:['Back'],secondaryMuscleGroups:['Biceps','Core','Hamstrings'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Stand with feet about hip-width apart and hold the bar just outside the legs.','Hinge at the hips, soften the knees, and keep the spine neutral.','Let the bar hang beneath the shoulders.','Row the bar toward the lower ribs while keeping the torso steady.','Lower the bar under control to the hanging position.'],breathingInstructions:'Inhale and brace before the pull; exhale as the bar rows toward you.',commonMistakes:['Rounding the back.','Using a large torso swing to move the bar.','Pulling the bar high toward the neck.'],safetyTips:['Start with a manageable load and a stable hinge.','Stop if you cannot maintain a comfortable neutral back position.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['seated_cable_row','wide_grip_lat_pulldown']),
  ExerciseGuide(exerciseId:'shoulder_press',exerciseName:'Shoulder Press',description:'A barbell overhead press for the shoulders and triceps.',primaryMuscleGroups:['Shoulders'],secondaryMuscleGroups:['Triceps','Core'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Set the bar securely at upper-chest height and take an even grip.','Stand with feet stable and brace your trunk.','Begin with the bar near the upper chest and elbows slightly forward.','Press overhead while moving the head clear of the bar path.','Lower the bar under control to the starting position.'],breathingInstructions:'Inhale and brace before pressing; exhale as the bar passes upward.',commonMistakes:['Overarching the lower back.','Pressing the bar around the face instead of a close path.','Using an uneven grip or bouncing the bar from the chest.'],safetyTips:['Use a rack and secure bar supports.','Avoid painful ranges and do not force the bar overhead if mobility is limited.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['lateral_raise','incline_dumbbell_press']),
  ExerciseGuide(exerciseId:'lateral_raise',exerciseName:'Lateral Raise',description:'A shoulder isolation movement lifting the arms out to the sides.',primaryMuscleGroups:['Shoulders'],secondaryMuscleGroups:['Traps'],equipmentRequirements:ExerciseEquipment.dumbbell,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Stand tall with a light dumbbell at each side and elbows softly bent.','Keep shoulders relaxed and wrists neutral.','Raise the arms outward to a comfortable height, usually around shoulder level.','Lower slowly without letting the weights swing.'],breathingInstructions:'Exhale as the arms rise; inhale as they lower.',commonMistakes:['Swinging the torso or using momentum.','Shrugging the shoulders up.','Raising weights much higher than comfortable.'],safetyTips:['Begin with light weights.','Stop or reduce range if you feel pinching in the shoulder.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['shoulder_press']),
  ExerciseGuide(exerciseId:'squat',exerciseName:'Squat',description:'A barbell squat pattern training the legs and hips with a braced trunk.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:['Glutes','Core'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Position the bar securely across the upper back and set your feet comfortably.','Brace your trunk and keep the whole foot grounded.','Sit the hips down and back while the knees track in line with the toes.','Descend only as far as you can maintain balance and a comfortable spine.','Drive through the floor to stand tall.'],breathingInstructions:'Take a breath and brace before descending; exhale as you stand through the effort.',commonMistakes:['Heels lifting or weight shifting to the toes.','Knees collapsing inward.','Dropping quickly into a depth you cannot control.'],safetyTips:['Use rack safeties set just below your controlled squat depth.','Start with a light load and stop for sharp pain.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['leg_press','romanian_deadlift']),
  ExerciseGuide(exerciseId:'leg_press',exerciseName:'Leg Press',description:'A machine-based lower-body press that trains the legs and hips.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:['Glutes'],equipmentRequirements:ExerciseEquipment.machine,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.compound,instructions:['Adjust the seat so you can begin with knees comfortably bent.','Place feet about shoulder-width on the platform.','Release the safety handles while keeping the platform controlled.','Lower until your hips remain against the pad and the range feels comfortable.','Press the platform away without forcefully locking the knees.'],breathingInstructions:'Inhale as the platform lowers; exhale while pressing it away.',commonMistakes:['Lowering so deeply that the lower back rounds.','Allowing knees to collapse inward.','Locking knees hard at the top.'],safetyTips:['Learn the machine safeties before loading it.','Keep hips and back supported against the pad.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['squat','leg_extension']),
  ExerciseGuide(exerciseId:'leg_extension',exerciseName:'Leg Extension',description:'A machine isolation exercise extending the knee to train the quadriceps.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:[],equipmentRequirements:ExerciseEquipment.machine,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Adjust the backrest and shin pad so the knee aligns with the machine pivot.','Sit with your back supported and grip the handles lightly.','Straighten the knees smoothly to raise the pad.','Pause briefly, then lower with control to the start.'],breathingInstructions:'Exhale as the legs extend; inhale as they lower.',commonMistakes:['Using momentum to kick the pad upward.','Setting the pad too high or too low on the shin.','Dropping the weight stack between repetitions.'],safetyTips:['Use a comfortable range and moderate resistance.','Stop if the knee joint feels sharp pain.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['leg_press','squat']),
  ExerciseGuide(exerciseId:'romanian_deadlift',exerciseName:'Romanian Deadlift',description:'A hip hinge emphasizing the hamstrings and glutes while the back remains braced.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:['Glutes','Back','Core'],equipmentRequirements:ExerciseEquipment.barbell,difficulty:ExerciseDifficulty.intermediate,category:ExerciseCategory.compound,instructions:['Stand tall holding the bar in front of the thighs with knees softly bent.','Brace your trunk and push the hips backward.','Lower the bar close along the legs while keeping the spine neutral.','Stop when hamstrings feel tension and your back position remains steady.','Drive hips forward to return to standing without leaning back.'],breathingInstructions:'Inhale and brace during the hinge; exhale as you return upright.',commonMistakes:['Squatting the movement instead of hinging.','Letting the bar drift away from the legs.','Rounding the back or forcing extra depth.'],safetyTips:['Keep the load light enough to maintain a neutral spine.','Range is individual; stop at controlled hamstring tension.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['squat','leg_press']),
  ExerciseGuide(exerciseId:'seated_leg_curl',exerciseName:'Seated Leg Curl',description:'A machine isolation movement bending the knees to train the hamstrings.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:['Calves'],equipmentRequirements:ExerciseEquipment.machine,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Adjust the seat and pads so the knees align with the pivot.','Position the lower pad just above the heels and secure the thigh restraint.','Curl the lower legs down and back in a smooth motion.','Pause briefly, then return slowly without letting the stack slam.'],breathingInstructions:'Exhale as you curl; inhale as you return.',commonMistakes:['Lifting the hips from the seat.','Using a jerking motion.','Allowing the stack to drop between repetitions.'],safetyTips:['Set pads securely but comfortably.','Use a range that does not cause knee discomfort.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['romanian_deadlift','leg_press']),
  ExerciseGuide(exerciseId:'standing_calf_raise',exerciseName:'Standing Calf Raise',description:'A standing raise that trains the calf muscles through ankle movement.',primaryMuscleGroups:['Legs'],secondaryMuscleGroups:[],equipmentRequirements:ExerciseEquipment.machine,difficulty:ExerciseDifficulty.beginner,category:ExerciseCategory.isolation,instructions:['Stand on the machine with the balls of the feet supported and heels free to move.','Keep knees softly extended and hold the handles for balance.','Raise the heels by pressing through the balls of the feet.','Pause at the top, then lower the heels slowly to a comfortable stretch.'],breathingInstructions:'Exhale as you rise onto the toes; inhale as you lower.',commonMistakes:['Bouncing at the bottom.','Using a very short range.','Rolling the ankles outward.'],safetyTips:['Use the machine safety lock and hold supports for balance.','Do not force a deep stretch if the ankle or Achilles is uncomfortable.'],mediaType:ExerciseGuideMediaType.loopingAnimation,alternativeExerciseIds:['leg_press','squat']),
];

final Set<String> _curatedExerciseGuideIds = {
  for (final guide in _curatedExerciseGuides) guide.exerciseId,
};

/// Every current exercise receives guide metadata. Hand-authored guides above
/// remain the source of detailed content; this builder supplies accurate,
/// movement-family guidance for the remaining catalog entries.
final List<ExerciseGuide> exerciseGuides = [
  ..._curatedExerciseGuides,
  for (final exercise in exerciseDatabase)
    if (!_curatedExerciseGuideIds.contains(exercise.stableId))
      _buildCatalogGuide(exercise),
];

final Map<String, ExerciseGuide> exerciseGuidesById = {
  for (final guide in exerciseGuides) guide.exerciseId: guide,
};

/// Returns null for a valid exercise ID without guide content, or an unknown ID.
ExerciseGuide? exerciseGuideById(String? exerciseId) {
  if (exerciseId == null || exerciseId.isEmpty) return null;
  final databaseContainsId = exerciseDatabase.any((exercise) => exercise.stableId == exerciseId);
  if (!databaseContainsId) return null;
  return exerciseGuidesById[exerciseId];
}

ExerciseGuide _buildCatalogGuide(ExerciseTemplate exercise) {
  final id = exercise.stableId;
  final category = _guideCategory(exercise);
  final primary = [exercise.muscleGroup];
  final secondary = switch (exercise.muscleGroup) {
    'Chest' => const ['Shoulders', 'Triceps'],
    'Back' => const ['Biceps', 'Core'],
    'Shoulders' => const ['Triceps'],
    'Biceps' || 'Triceps' => const ['Forearms'],
    'Legs' => const ['Glutes', 'Core'],
    'Core' => const ['Shoulders'],
    'Forearms' => const ['Biceps'],
    'Glutes' => const ['Legs', 'Core'],
    _ => const <String>[],
  };
  final instructions = _instructionsFor(id, exercise);
  final alternatives = exerciseDatabase
      .where((candidate) => candidate.stableId != id && candidate.muscleGroup == exercise.muscleGroup)
      .take(2)
      .map((candidate) => candidate.stableId)
      .toList();
  return ExerciseGuide(
    exerciseId: id,
    exerciseName: exercise.name,
    description: '${exercise.name} is a ${exercise.muscleGroup.toLowerCase()} exercise performed with ${_equipmentName(exercise.equipment)}.',
    primaryMuscleGroups: primary,
    secondaryMuscleGroups: secondary,
    equipmentRequirements: exercise.equipment,
    difficulty: category == ExerciseCategory.compound ? ExerciseDifficulty.intermediate : ExerciseDifficulty.beginner,
    category: category,
    instructions: instructions,
    breathingInstructions: 'Breathe out during the effort and breathe in during the controlled return. Keep breathing steadily; do not hold your breath for repeated movements.',
    commonMistakes: _mistakesFor(exercise),
    safetyTips: [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    alternativeExerciseIds: alternatives,
    mediaType: ExerciseGuideMediaType.loopingAnimation,
  );
}

ExerciseCategory _guideCategory(ExerciseTemplate exercise) {
  if (exercise.isConditioning) return ExerciseCategory.conditioning;
  if (exercise.equipment == ExerciseEquipment.bodyweight) return ExerciseCategory.bodyweight;
  final id = exercise.stableId;
  if (const ['press', 'squat', 'deadlift', 'row', 'pulldown', 'pull_ups', 'dips', 'lunge']
      .any(id.contains)) return ExerciseCategory.compound;
  return ExerciseCategory.isolation;
}

List<String> _instructionsFor(String id, ExerciseTemplate exercise) {
  if (id == 'crunch' || id == 'cable_crunch') {
    return [
      'Lie on your back for a crunch or face the cable stack for a cable crunch; set a comfortable starting position.',
      'Brace gently and curl the rib cage toward the pelvis without pulling the neck.',
      'Pause when the abdominal muscles shorten, keeping the movement small and controlled.',
      'Lower slowly to the starting position without letting the weight stack drop.',
    ];
  }
  if (id == 'plank') {
    return [
      'Set the forearms or hands beneath the shoulders and extend the legs behind you.',
      'Create a steady line through the head, trunk and legs with the abdomen gently braced.',
      'Hold while breathing normally and keeping the hips from sagging or lifting.',
      'End the hold when you can no longer maintain the steady position.',
    ];
  }
  if (id == 'mountain_climbers') {
    return [
      'Start in a high plank with hands beneath the shoulders and the trunk braced.',
      'Bring one knee forward beneath the torso while keeping the shoulders over the hands.',
      'Return that foot and alternate legs at a controlled pace.',
      'Keep the hips relatively steady and stop if your plank position breaks down.',
    ];
  }
  if (id == 'superman') {
    return [
      'Lie face down with arms reaching overhead and legs comfortably extended.',
      'Brace gently and lift the arms and legs a small distance from the floor.',
      'Pause briefly without forcing the neck or arching as far as possible.',
      'Lower smoothly and relax before repeating.',
    ];
  }
  if (id == 'glute_bridge') {
    return [
      'Lie on your back with knees bent, feet flat and arms relaxed at your sides.',
      'Brace gently and press through the feet to lift the hips.',
      'Stop when the trunk and thighs form a comfortable line; avoid arching the back.',
      'Lower the hips slowly to the floor.',
    ];
  }
  if (id == 'reverse_lunge') {
    return [
      'Stand tall with feet about hip-width apart and keep your balance centered.',
      'Step one foot backward and bend both knees to a comfortable depth.',
      'Keep the front foot grounded and the front knee aligned with the toes.',
      'Push through the front foot to return to standing, then alternate sides.',
    ];
  }
  if (id == 'leg_extension') {
    return [
      'Adjust the seat so the knee aligns with the machine pivot and the shin pad rests comfortably.',
      'Sit supported and straighten the knees to raise the pad smoothly.',
      'Pause briefly without snapping the knees straight.',
      'Lower the pad under control to the starting position.',
    ];
  }
  if (id == 'seated_leg_curl') {
    return [
      'Adjust the seat and pads so the knees align with the machine pivot.',
      'Keep the thighs supported and curl the lower legs down against the pad.',
      'Pause briefly when the hamstrings are engaged.',
      'Return the pad slowly without lifting the hips or dropping the stack.',
    ];
  }
  if (id == 'dumbbell_calf_raise' || id == 'standing_calf_raise') {
    return [
      'Stand securely with the balls of the feet supported and heels free to move.',
      'Hold the support or weights steadily and raise the heels by pressing through the feet.',
      'Pause briefly at the top without rolling the ankles.',
      'Lower the heels slowly to a comfortable stretch.',
    ];
  }
  if (id.contains('pulldown') || id == 'pull_ups') {
    return [
      'Take a secure grip and sit or hang in a stable starting position.',
      'Keep the chest comfortably lifted and draw the elbows down to bring the bar or body through the pulling range.',
      'Pause briefly without shrugging or swinging.',
      'Return the arms overhead slowly while maintaining control.',
    ];
  }
  if (id.contains('row') || id == 't_bar_row') {
    return [
      'Set a stable seated or hip-hinged position and take a secure grip on the handle or bar.',
      'Brace the trunk and draw the elbows back to bring the resistance toward the torso.',
      'Keep the shoulders relaxed and avoid using a large torso swing.',
      'Reach forward or lower the bar slowly to the starting position.',
    ];
  }
  if (id.contains('curl')) {
    return [
      'Set up with the bar, dumbbells, cable handle or machine grip held securely.',
      'Keep the upper arms supported or close to the sides as the elbows bend.',
      'Bring the resistance toward the shoulders without swinging the body.',
      'Straighten the elbows slowly to return to the start.',
    ];
  }
  if (id.contains('pushdown') || id.contains('extension') || id == 'skull_crushers') {
    return [
      'Set up the cable, dumbbell or bar securely and begin with the elbows comfortably bent.',
      'Keep the upper arms steady and straighten the elbows to move the resistance.',
      'Pause briefly without forcefully locking the joints.',
      'Bend the elbows slowly to return to the start position.',
    ];
  }
  if (id.contains('fly') || id == 'pec_deck') {
    return [
      'Set the cable handles or machine pads so the shoulders feel comfortable and the elbows stay softly bent.',
      'Bring the arms together in a smooth arc using the chest rather than turning the movement into a press.',
      'Pause briefly as the hands or pads meet in front of the chest.',
      'Open the arms slowly to the comfortable starting range.',
    ];
  }
  if (id.contains('squat') || id == 'hack_squat' || id == 'leg_press') {
    return [
      'Set your feet securely and brace gently before moving.',
      'Bend the hips and knees together while keeping the whole foot supported.',
      'Descend only as far as you can stay balanced and comfortable.',
      'Press through the feet to return smoothly without forcefully locking the knees.',
    ];
  }
  if (id.contains('deadlift')) {
    return [
      'Stand with the bar or dumbbells close to the legs and knees softly bent.',
      'Push the hips back while keeping the trunk braced and the resistance close.',
      'Stop at a comfortable hamstring stretch before the back position changes.',
      'Drive the hips forward to stand tall, then lower under control.',
    ];
  }
  if (id.contains('push_up') || id == 'dips') {
    return [
      'Set the hands on the floor or bars and brace the trunk in a stable position.',
      'Bend the elbows to lower the body through a comfortable range.',
      'Keep the shoulders controlled and the trunk steady.',
      'Press through the hands to return to the starting position.',
    ];
  }
  if (exercise.muscleGroup == 'Shoulders') {
    return [
      'Set the cable, machine or weights in a stable starting position with shoulders relaxed.',
      'Move the arms through the intended shoulder path without swinging the torso.',
      'Pause briefly at a comfortable end position.',
      'Return the arms slowly while keeping the resistance under control.',
    ];
  }
  return [
    'Set your body and the ${_equipmentName(exercise.equipment)} in a stable starting position.',
    'Move the target area through a comfortable range while keeping the rest of the body controlled.',
    'Pause briefly at the end of the working phase.',
    'Return slowly to the starting position before repeating.',
  ];
}

List<String> _mistakesFor(ExerciseTemplate exercise) => switch (exercise.muscleGroup) {
      'Chest' || 'Triceps' => const ['Using momentum instead of controlling the resistance.', 'Allowing the shoulders or wrists to move into an uncomfortable position.'],
      'Back' || 'Biceps' => const ['Jerking the torso to move the resistance.', 'Shrugging or letting the return phase become uncontrolled.'],
      'Legs' => const ['Losing balance or allowing the knees to collapse inward.', 'Forcing a depth or range that cannot be controlled.'],
      'Shoulders' => const ['Swinging the body to create momentum.', 'Shrugging or forcing the arms beyond a comfortable range.'],
      _ => const ['Moving too quickly to control the exercise.', 'Holding the breath or allowing the body position to drift.'],
    };

String _equipmentName(ExerciseEquipment equipment) => switch (equipment) {
      ExerciseEquipment.unknown => 'available equipment',
      ExerciseEquipment.barbell => 'a barbell',
      ExerciseEquipment.dumbbell => 'dumbbells',
      ExerciseEquipment.machine => 'a machine',
      ExerciseEquipment.cable => 'a cable station',
      ExerciseEquipment.bodyweight => 'bodyweight',
      ExerciseEquipment.kettlebell => 'a kettlebell',
      ExerciseEquipment.resistanceBand => 'a resistance band',
    };
