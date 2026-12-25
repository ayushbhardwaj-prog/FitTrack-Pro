import '../models/exercise_guide.dart';
import 'exercise_data.dart';

/// Detailed guide content sourced from the Open Exercises Dataset.
const List<ExerciseGuide> openExercisesDatasetGuides = [
  ExerciseGuide(
    exerciseId: 'dumbbell_fly',
    exerciseName: 'Dumbbell Fly',
    description: 'Dumbbell Fly is a chest exercise using bench, dumbbell.',
    primaryMuscleGroups: ['Chest'],
    secondaryMuscleGroups: ['Shoulders'],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Lie flat on a bench with feet planted and your shoulder blades set back against the pad.',
        'Hold two dumbbells above your chest with palms facing each other and a soft bend in your elbows.',
        'Open your arms in wide arcs until your upper arms are roughly level with your torso.',
        'Sweep both dumbbells back together above your chest along the same arc.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep the bend in your elbows steady throughout the movement.',
        'Stop lowering before your shoulders roll forward or pull painfully at the front.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-fly.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'machine_incline_chest_press',
    exerciseName: 'Machine Incline Chest Press',
    description: 'Machine Incline Chest Press is a chest exercise using machine.',
    primaryMuscleGroups: ['Chest'],
    secondaryMuscleGroups: ['Shoulders', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Adjust the incline press seat so the handles align with your upper chest and sit with both feet flat.',
        'Set your upper back against the pad and grip the handles with your wrists straight and elbows just below shoulder level.',
        'Press the handles forward and upward along the machine track until your arms are extended without forcefully locking your elbows.',
        'Return the handles slowly back to a controlled stretch across your upper chest.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your shoulder blades retracted against the pad so your upper chest drives the press.',
        'Avoid lifting your glutes or arching your lower back sharply off the backrest.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/machine-incline-chest-press.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'incline_push_up',
    exerciseName: 'Incline Push-Up',
    description: 'Incline Push-Up is a chest exercise using bench.',
    primaryMuscleGroups: ['Chest'],
    secondaryMuscleGroups: ['Shoulders', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Place your hands just wider than shoulder width on the edge of a sturdy bench and step back into a straight plank.',
        'Brace your core and squeeze your glutes to keep your hips aligned with your shoulders.',
        'Bend your elbows at roughly a 45-degree angle from your torso to lower your chest smoothly toward the edge of the bench.',
        'Press through your palms to straighten your arms and return to the starting position.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Lower your chest rather than your face toward the bench edge.',
        'Keep your body rigid from head to heels without letting your lower back arch.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/incline-push-up.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'decline_push_up',
    exerciseName: 'Decline Push-Up',
    description: 'Decline Push-Up is a chest exercise using bench.',
    primaryMuscleGroups: ['Chest'],
    secondaryMuscleGroups: ['Shoulders', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Place your toes on a sturdy bench and set your hands on the floor just outside shoulder width.',
        'Brace your core and squeeze your glutes so your body forms a straight line from heels to head.',
        'Bend your elbows diagonally back to lower your chest smoothly toward the floor.',
        'Press firmly through both palms until your arms straighten back to the plank.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Maintain a straight line from your heels to your head without letting your hips sag.',
        'Keep your neck neutral by looking slightly ahead of your hands rather than down at your toes.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/decline-push-up.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_pullover',
    exerciseName: 'Dumbbell Pullover',
    description: 'Dumbbell Pullover is a back exercise using bench, dumbbell.',
    primaryMuscleGroups: ['Chest', 'Back'],
    secondaryMuscleGroups: ['Triceps'],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Lie face up on a flat bench with feet planted and your upper back resting firmly on the pad.',
        'Cup the underside of one dumbbell end with both palms and hold it straight above your chest.',
        'Keep a slight bend in your elbows as you lower the dumbbell back in an arc behind your head.',
        'Pull the dumbbell smoothly along the same arc until it returns above your chest.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'End the backward reach before your lower back arches off the bench.',
        'Keep your elbows slightly bent at a fixed angle instead of turning the movement into a triceps extension.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-pullover.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_seated_chest_press',
    exerciseName: 'Band Seated Chest Press',
    description: 'Band Seated Chest Press is a chest exercise using resistance band.',
    primaryMuscleGroups: ['Chest'],
    secondaryMuscleGroups: ['Shoulders', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.compound,
    instructions: [
        'Sit tall on a chair or the floor with a resistance band wrapped across your upper back and the ends gripped beside your chest.',
        'Set your shoulder blades back and down with elbows angled roughly 45 degrees from your torso.',
        'Press both hands straight forward until your arms are extended in front of your chest.',
        'Bend your elbows slowly to bring your hands back beside your chest under tension.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Position the band smoothly across your shoulder blades well below your neck.',
        'Keep your torso tall and avoid rounding your shoulders forward at full extension.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-seated-chest-press.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_single_arm_lat_pulldown',
    exerciseName: 'Cable Single-Arm Lat Pulldown',
    description: 'Cable Single-Arm Lat Pulldown is a back exercise using cable.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Biceps', 'Forearms'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand facing a high pulley and reach up for the handle with one hand.',
        'Draw your elbow down toward the same hip to bring your hand beside your shoulder.',
        'Extend your arm overhead again under control.',
        'Switch sides and repeat the movement.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your ribs down without leaning away from the working side.',
        'Keep your forearm in line with the cable as you draw your elbow toward your hip.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-single-arm-lat-pulldown.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_straight_arm_pulldown',
    exerciseName: 'Cable Straight-Arm Pulldown',
    description: 'Cable Straight-Arm Pulldown is a back exercise using cable.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Chest', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand facing a high pulley with feet hip-width apart and grip the bar overhand above shoulder height.',
        'Step back slightly and hinge mildly at your hips until the cable is taut and your torso is braced.',
        'Sweep the bar down in a wide arc toward your thighs while holding a slight bend in your elbows.',
        'Squeeze your lats briefly at the bottom, then raise the bar back overhead under control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your ribs down as you reach toward the pulley.',
        'Keep your elbow angle fixed so your lats do the work rather than your triceps.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-straight-arm-pulldown.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'machine_high_row',
    exerciseName: 'Machine High Row',
    description: 'Machine High Row is a back exercise using machine.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Biceps', 'Shoulders'],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Adjust the high-row seat so you can reach the handles above and in front of you with your feet planted.',
        'Take both handles and let your arms extend while keeping your chest against the pad.',
        'Pull the handles downward and back toward your ribs by driving your elbows behind you and squeezing your shoulder blades together.',
        'Extend your arms slowly back along the machine path until your lats reach a full stretch.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your chest in contact with the pad instead of leaning far backward as you pull.',
        'Lead with your elbows and pull your shoulders down away from your ears.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/machine-high-row.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_seated_high_row',
    exerciseName: 'Cable Seated High Row',
    description: 'Cable Seated High Row is a back exercise using cable.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Biceps', 'Shoulders'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Sit tall facing a high pulley with knees softly bent and feet braced securely.',
        'Reach up and forward to grip the handle with both arms extended under tension.',
        'Drive your elbows down and back to pull the handle toward your lower chest or ribs.',
        'Squeeze your shoulder blades briefly, then extend your arms back up under control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your torso upright instead of rocking backward.',
        'Pull your shoulders down away from your ears as the handle moves toward you.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-seated-high-row.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_shrug',
    exerciseName: 'Barbell Shrug',
    description: 'Barbell Shrug is a back exercise using barbell.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Forearms'],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand tall holding the bar in front of your thighs with straight arms.',
        'Raise your shoulders toward your ears while keeping your neck long.',
        'Let your shoulders descend slowly to the start.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Move your shoulders strictly straight up and down without rolling them forward or back.',
        'Keep your elbows locked straight and pause briefly at the top of each shrug.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-shrug.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_seated_row',
    exerciseName: 'Band Seated Row',
    description: 'Band Seated Row is a back exercise using resistance band.',
    primaryMuscleGroups: ['Back'],
    secondaryMuscleGroups: ['Biceps', 'Shoulders'],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.compound,
    instructions: [
        'Sit tall on the floor with your legs extended straight, loop a resistance band across your arches, and hold an end in each hand.',
        'Brace your core, sit upright with a neutral spine, and start with your arms extended forward.',
        'Pull both elbows smoothly back alongside your waist while squeezing your shoulder blades together.',
        'Extend your arms slowly toward your feet without letting the band pull your shoulders into a slouch.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep the band anchored across the middle arches of your feet so it cannot slip off your toes.',
        'Keep your shoulders pulled down away from your ears throughout the pull.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-seated-row.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'reverse_pec_deck_fly',
    exerciseName: 'Reverse Pec Deck Fly',
    description: 'Reverse Pec Deck Fly is a shoulders exercise using machine.',
    primaryMuscleGroups: ['Shoulders'],
    secondaryMuscleGroups: ['Back'],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Set the handles for a reverse fly and sit facing the pad with your chest supported and handles at shoulder height.',
        'Reach forward to grasp the handles with a neutral or overhand grip and keep a slight bend in your elbows.',
        'Sweep your arms smoothly backward in a wide arc until they align with your torso, squeezing your rear delts and upper back.',
        'Control the handles slowly back to the starting position without letting the weight stack touch down.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your shoulders pulled down away from your ears instead of shrugging into your upper traps.',
        'Stop once your arms are roughly in line with your back rather than pinching your shoulder blades together excessively.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/reverse-pec-deck-fly.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_upright_row',
    exerciseName: 'Barbell Upright Row',
    description: 'Barbell Upright Row is a shoulders exercise using barbell.',
    primaryMuscleGroups: ['Shoulders', 'Back'],
    secondaryMuscleGroups: ['Biceps'],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand tall with feet hip-width apart and hold a barbell in front of your thighs with a shoulder-width overhand grip.',
        'Brace your core and keep your chest upright.',
        'Pull the bar straight upward close to your torso by leading with your elbows out and up toward shoulder level.',
        'Lower the bar smoothly back down to your thighs under full control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Stop pulling once your elbows reach shoulder height or slightly below to keep your shoulders comfortable.',
        'Keep your wrists straight below your elbows and avoid leaning back for momentum.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-upright-row.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_front_raise',
    exerciseName: 'Dumbbell Front Raise',
    description: 'Dumbbell Front Raise is a shoulders exercise using dumbbell.',
    primaryMuscleGroups: ['Shoulders'],
    secondaryMuscleGroups: ['Chest'],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand with a dumbbell in front of each thigh and your palms facing your body.',
        'Raise both dumbbells forward until your hands reach shoulder height.',
        'Lower the dumbbells gradually to your thighs.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your elbows slightly bent and your torso still.',
        'Avoid swinging your hips or lifting the dumbbells higher than shoulder level.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-front-raise.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_lateral_raise',
    exerciseName: 'Band Lateral Raise',
    description: 'Band Lateral Raise is a shoulders exercise using resistance band.',
    primaryMuscleGroups: ['Shoulders'],
    secondaryMuscleGroups: ['Back'],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand tall on the center of a resistance band with feet hip-width apart and hold the ends beside your hips.',
        'Brace your core, keep a slight fixed bend in your elbows, and relax your shoulders away from your ears.',
        'Raise both arms smoothly out to the sides until they reach shoulder height with your palms facing down.',
        'Lower both hands slowly back to your thighs while resisting the band\'s pull throughout the descent.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Lead with your elbows and stop around shoulder height to keep tension squarely on your side delts.',
        'Avoid shrugging your traps or leaning backward to heave your arms upward.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-lateral-raise.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_rear_delt_row',
    exerciseName: 'Cable Rear Delt Row',
    description: 'Cable Rear Delt Row is a back exercise using cable.',
    primaryMuscleGroups: ['Shoulders', 'Back'],
    secondaryMuscleGroups: ['Biceps'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Attach a rope to a chest-height pulley and stand facing the machine in an athletic stance.',
        'Grip both rope ends palms down and step back until your arms are extended under tension.',
        'Pull the rope ends toward your upper chest while driving your elbows wide and back.',
        'Squeeze your upper back briefly, then extend your arms forward under control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your shoulders away from your ears.',
        'Keep your torso steady rather than leaning backward to complete the pull.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-rear-delt-row.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_incline_curl',
    exerciseName: 'Dumbbell Incline Curl',
    description: 'Dumbbell Incline Curl is a biceps exercise using adjustable bench, dumbbell.',
    primaryMuscleGroups: ['Biceps'],
    secondaryMuscleGroups: ['Forearms'],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Set an adjustable bench to a moderate incline, sit back, and plant both feet flat.',
        'Hold a dumbbell in each hand palms forward, letting your arms hang vertically behind your torso.',
        'Bend your elbows to curl both dumbbells toward your shoulders without swinging your upper arms forward.',
        'Lower the dumbbells slowly until your arms hang straight at your sides again.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your shoulders resting against the backrest throughout the curl.',
        'Avoid letting your elbows drift forward as you lift or swinging the weights from the bottom.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-incline-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_concentration_curl',
    exerciseName: 'Dumbbell Concentration Curl',
    description: 'Dumbbell Concentration Curl is a biceps exercise using bench, dumbbell.',
    primaryMuscleGroups: ['Biceps'],
    secondaryMuscleGroups: ['Forearms'],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Sit on the edge of a bench with feet wide and hold a dumbbell palms up in one hand.',
        'Lean forward slightly and brace the back of that upper arm firmly against your inner thigh.',
        'Bend your elbow to curl the dumbbell toward your shoulder, then lower it nearly straight under control.',
        'Finish the working arm, then switch sides and repeat.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your upper arm anchored against your thigh so your forearm does all the moving.',
        'Avoid swinging your shoulder or twisting your torso to lift the dumbbell.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-concentration-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_incline_curl',
    exerciseName: 'Cable Incline Curl',
    description: 'Cable Incline Curl is a biceps exercise using adjustable bench, cable.',
    primaryMuscleGroups: ['Biceps'],
    secondaryMuscleGroups: ['Forearms'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Set an incline bench facing a low pulley and grasp its bar with an underhand grip.',
        'Rest your chest against the pad and extend your arms toward the pulley.',
        'Bend your elbows to draw the bar toward your forehead.',
        'Lower the bar under control until your arms lengthen again.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your chest on the pad and your upper arms still.',
        'Keep your wrists straight as the cable draws your forearms forward.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-incline-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_reverse_curl',
    exerciseName: 'Barbell Reverse Curl',
    description: 'Barbell Reverse Curl is a forearms exercise using barbell.',
    primaryMuscleGroups: ['Biceps', 'Forearms'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand tall with feet hip-width apart and hold a barbell in front of your thighs with a shoulder-width overhand grip.',
        'Tuck your elbows snugly against your sides and brace your core.',
        'Curl the bar smoothly upward toward your shoulders while keeping your palms down and wrists flat.',
        'Lower the bar slowly back to full arm extension under full control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your knuckles aligned straight with your forearms rather than letting your wrists bend back.',
        'Avoid swaying your torso or swinging your elbows forward to lift heavier loads.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-reverse-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_single_arm_triceps_pushdown',
    exerciseName: 'Cable Single-Arm Triceps Pushdown',
    description: 'Cable Single-Arm Triceps Pushdown is a triceps exercise using cable.',
    primaryMuscleGroups: ['Triceps'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand facing a high pulley with one hand on the handle and your elbow bent at your side.',
        'Press the handle down until your working arm straightens beside your thigh.',
        'Bend your elbow to return the handle to waist level.',
        'Switch sides and repeat the movement.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your shoulder above your hip throughout the press.',
        'Pin your working elbow beside your ribs instead of letting it drift forward.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-single-arm-triceps-pushdown.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_triceps_kickback',
    exerciseName: 'Dumbbell Triceps Kickback',
    description: 'Dumbbell Triceps Kickback is a triceps exercise using dumbbell.',
    primaryMuscleGroups: ['Triceps'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand with your feet hip-width apart holding a dumbbell in each hand, bend your knees slightly, and hinge forward at the hips with a flat back.',
        'Draw both elbows up alongside your torso so your upper arms are parallel to the floor and your elbows are bent roughly 90 degrees.',
        'Keeping your upper arms locked in place, extend both elbows backward until your arms are straight and your triceps are fully contracted.',
        'Bend your elbows with control to lower the dumbbells back to the starting angle.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your upper arms pinned high beside your ribs instead of letting your elbows swing forward and back.',
        'Choose a manageable weight so you can pause briefly at full extension without swinging.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-triceps-kickback.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_overhead_triceps_extension',
    exerciseName: 'Band Overhead Triceps Extension',
    description: 'Band Overhead Triceps Extension is a triceps exercise using resistance band.',
    primaryMuscleGroups: ['Triceps'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand on one end of a resistance band with one or both feet and grip the top loop behind your head with both hands.',
        'Point your elbows straight upward beside your ears, brace your core, and keep your rib cage stacked down.',
        'Extend both elbows smoothly upward until your arms reach full lockout directly overhead.',
        'Lower your hands slowly behind your head into a full triceps stretch while keeping your upper arms vertical.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your elbows pointing up and relatively close together rather than flaring wide to the sides.',
        'Avoid overarching your lower back as band tension increases toward overhead lockout.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-overhead-triceps-extension.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_behind_the_back_wrist_curl',
    exerciseName: 'Barbell Behind-the-Back Wrist Curl',
    description: 'Barbell Behind-the-Back Wrist Curl is a forearms exercise using barbell.',
    primaryMuscleGroups: ['Forearms'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Stand holding the bar behind your thighs with your palms facing back.',
        'Bend your wrists to draw the bar up toward the backs of your legs.',
        'Uncurl your wrists slowly to lower the bar.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your elbows straight and shoulders still throughout the curl.',
        'Lower the bar smoothly down into your fingers without letting your grip slip.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-behind-the-back-wrist-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_reverse_wrist_curl',
    exerciseName: 'Barbell Reverse Wrist Curl',
    description: 'Barbell Reverse Wrist Curl is a forearms exercise using barbell, bench.',
    primaryMuscleGroups: ['Forearms'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Kneel beside a bench and rest your forearms palms down on the pad with your hands holding the bar just beyond its edge.',
        'Lift your knuckles by bending your wrists back.',
        'Lower the bar slowly while your forearms remain on the bench.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your fingers closed firmly around the bar and forearms flat on the bench.',
        'Use a light barbell and move slowly without jerking your wrists upward.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-reverse-wrist-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_wrist_curl',
    exerciseName: 'Band Wrist Curl',
    description: 'Band Wrist Curl is a forearms exercise using resistance band.',
    primaryMuscleGroups: ['Forearms'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Sit with the band pinned under your feet, palms up and forearms supported on your thighs.',
        'Curl your hands toward your forearms while the band stretches.',
        'Lower your hands past the edges of your knees.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your forearms flat on your thighs so only your wrists move.',
        'Pause briefly at the top of each curl instead of bouncing the band.'
    ],
    commonMistakes: ['Swinging the torso or shrugging to move the resistance.', 'Letting the shoulders roll forward during the return.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-wrist-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_front_squat',
    exerciseName: 'Barbell Front Squat',
    description: 'Barbell Front Squat is a legs exercise using barbell.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: ['Back'],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Rack a barbell across your front shoulders with a clean or cross-arm grip, step back with feet shoulder-width apart, and lift your elbows high.',
        'Brace your core tightly and keep your chest proud.',
        'Bend your knees and hips to descend as far as you can while keeping your elbows lifted and your feet flat.',
        'Drive evenly through your midfoot and heels to stand tall while keeping your elbows elevated.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your elbows pointing high and forward so your upper back does not round under the bar.',
        'Keep your heels grounded flat on the floor throughout the full depth of the squat.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-front-squat.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_bulgarian_split_squat',
    exerciseName: 'Dumbbell Bulgarian Split Squat',
    description: 'Dumbbell Bulgarian Split Squat is a legs exercise using bench, dumbbell.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Hold the dumbbells at your sides and rest the top of your rear foot on the bench behind you.',
        'Brace your core and lower your hips by bending your front knee until your front thigh approaches parallel.',
        'Push through your front foot to straighten that leg and rise.',
        'Complete the working leg, then switch sides and repeat.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep enough sideways distance between your feet to balance comfortably.',
        'Track your front knee over your toes and avoid letting your rear leg do most of the pushing.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-bulgarian-split-squat.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_step_up',
    exerciseName: 'Dumbbell Step-Up',
    description: 'Dumbbell Step-Up is a legs exercise using box, dumbbell.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand facing a sturdy box holding a dumbbell in each hand at your sides with your chest tall.',
        'Place your entire working foot firmly on top of the box.',
        'Drive through the heel and midfoot of your elevated leg to lift your body straight up until that hip and knee are fully extended.',
        'Lower your trailing foot slowly back to the floor under control, and switch legs after completing one side.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Push through the foot on the box and keep the push from the trailing foot small.',
        'Keep your front knee aligned over your toes rather than letting it cave inward.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-step-up.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'lying_leg_curl',
    exerciseName: 'Lying Leg Curl',
    description: 'Lying Leg Curl is a legs exercise using machine.',
    primaryMuscleGroups: ['Legs'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Lie face down with your knees aligned with the machine pivot and the roller against your lower calves, just above your heels.',
        'Take the handles and keep your hips against the pad.',
        'Flex your knees smoothly to curl the roller up toward your glutes, squeezing your hamstrings firmly at the top.',
        'Lower the pad slowly back toward full leg extension without letting the weight stack drop abruptly.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your hips glued to the pad instead of lifting your glutes up as you curl the weight.',
        'Move through a full controlled range rather than swinging the pad up with momentum.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/lying-leg-curl.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dumbbell_walking_lunge',
    exerciseName: 'Dumbbell Walking Lunge',
    description: 'Dumbbell Walking Lunge is a legs exercise using dumbbell.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.dumbbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand tall holding a dumbbell in each hand at your sides with your shoulders back and core braced.',
        'Step forward and bend both knees, bringing your rear knee toward the floor with the front foot flat.',
        'Push through your front foot to stand up and smoothly step your rear foot forward into the next lunge.',
        'Continue alternating legs with each step while maintaining an upright torso and steady rhythm.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your feet about hip-width apart from side to side as you step.',
        'Keep your front knee aligned over your toes and avoid letting your torso slump forward.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dumbbell-walking-lunge.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'seated_calf_raise',
    exerciseName: 'Seated Calf Raise',
    description: 'Seated Calf Raise is a legs exercise using machine.',
    primaryMuscleGroups: ['Legs'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Sit with the balls of your feet on the footplate and your heels free, then secure the pads just above your knees.',
        'Raise your heels enough to take pressure off the catch, then release the safety lever.',
        'Lower your heels until you feel a comfortable stretch through your calves.',
        'Raise your heels smoothly and reengage the catch before removing your legs when finished.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Pause briefly at the bottom stretch on every repetition instead of bouncing the weight upward.',
        'Push evenly across the balls of both feet so your ankles do not roll outward.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/seated-calf-raise.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'machine_hip_abduction',
    exerciseName: 'Machine Hip Abduction',
    description: 'Machine Hip Abduction is a glutes exercise using machine.',
    primaryMuscleGroups: ['Glutes'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Sit with your back against the pad, feet on the rests and the pads against your outer thighs just above the knees.',
        'Grip the side handles to stabilize your pelvis.',
        'Press your knees outward against the pads by squeezing your outer glutes until your legs reach a full comfortable spread.',
        'Control the pads slowly back together without letting the weight stack slam.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep both feet in contact with the rests as you spread your knees.',
        'Keep your torso steady instead of rocking forward and back with each repetition.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/machine-hip-abduction.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_sumo_deadlift',
    exerciseName: 'Barbell Sumo Deadlift',
    description: 'Barbell Sumo Deadlift is a legs exercise using barbell.',
    primaryMuscleGroups: ['Legs', 'Glutes'],
    secondaryMuscleGroups: ['Forearms', 'Back'],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand with a wide stance over a barbell, turn your toes outward roughly 45 degrees, and grip the bar straight down inside your knees.',
        'Pull your chest upright, engage your lats to remove slack, and drive your knees outward over your toes.',
        'Push the floor apart smoothly through both feet to extend your hips and knees until standing tall.',
        'Hinge back at your hips and bend your knees to lower the bar smoothly back to the floor.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your knees tracking outward in line with your toes throughout the pull.',
        'Keep the bar grazing close against your shins and finish tall without leaning backward.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-sumo-deadlift.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'barbell_hip_thrust',
    exerciseName: 'Barbell Hip Thrust',
    description: 'Barbell Hip Thrust is a glutes exercise using barbell, bench.',
    primaryMuscleGroups: ['Glutes'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.barbell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Sit on the floor with your upper back braced across a flat bench, feet planted hip-width apart, and a barbell centered over your hip creases.',
        'Hold the bar steady with both hands, tuck your chin slightly, and brace your core tightly.',
        'Drive through your heels to raise your hips until your torso and thighs form a horizontal line with shins vertical.',
        'Squeeze your glutes firmly at the top, then hinge at your hips to lower your pelvis smoothly back down.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your ribs tucked down so you extend cleanly through your glutes without arching your lower back.',
        'Use a folded towel beneath the bar if it presses uncomfortably into your hips.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/barbell-hip-thrust.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_glute_kickback',
    exerciseName: 'Band Glute Kickback',
    description: 'Band Glute Kickback is a glutes exercise using resistance band.',
    primaryMuscleGroups: ['Glutes'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Loop a low-anchored band around one ankle, face the anchor, and hinge slightly forward using a wall or chair for balance.',
        'Brace your core and keep your standing knee slightly soft with your pelvis square.',
        'Drive your banded leg smoothly backward by squeezing your glute until your hip reaches full extension.',
        'Bring your foot slowly back beneath you under tension, then switch legs after finishing one side.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Stop extending your leg before your lower back begins to arch.',
        'Keep your hips square to the anchor rather than opening your working hip outward.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-glute-kickback.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_glute_kickback',
    exerciseName: 'Cable Glute Kickback',
    description: 'Cable Glute Kickback is a glutes exercise using cable.',
    primaryMuscleGroups: ['Glutes'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Fasten the low cable cuff around one ankle and face the machine with a slight forward lean.',
        'Drive the cuffed leg behind you from the hip while keeping the knee softly bent.',
        'Bring the foot back beneath your hip without letting the stack drop.',
        'Switch sides and repeat the movement.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep both hip bones facing the machine.',
        'Avoid arching your lower back to swing your leg higher.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-glute-kickback.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'glute_ham_raise',
    exerciseName: 'Glute-Ham Raise',
    description: 'Glute-Ham Raise is a glutes exercise using hyperextension bench.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: ['Back'],
    equipmentRequirements: ExerciseEquipment.machine,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Use a horizontal hyperextension bench designed for glute-ham raises, with a rounded thigh pad, ankle rollers and footplate.',
        'Secure your ankles, brace your feet against the plate and position your knees just behind the rounded pad.',
        'Start tall with your knees bent at 90 degrees, torso upright, arms crossed over your chest, and glutes and abs tightly braced.',
        'Lower your torso forward and downward slowly by extending your knees while keeping a straight line from your knees through your shoulders.',
        'At horizontal, contract your hamstrings and glutes forcefully to curl your body smoothly back up to the upright starting position.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your hips extended in line with your torso rather than bending sharply at the waist.',
        'Keep your feet firmly against the plate as your body pivots around the knees.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/glute-ham-raise.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_lateral_walk',
    exerciseName: 'Band Lateral Walk',
    description: 'Band Lateral Walk is a glutes exercise using resistance band.',
    primaryMuscleGroups: ['Glutes'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Loop a resistance band around your ankles or just above your knees and stand in a shallow athletic quarter squat with feet hip-width apart.',
        'Keep your chest tall, core braced, and toes pointing straight forward.',
        'Step smoothly out to one side with your lead foot, then bring your trailing foot partway in without losing tension on the band.',
        'Keep the same lead foot as you step in one direction, then lead with the other foot to travel back the same distance.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep enough space between your feet so the band never goes slack.',
        'Avoid swaying your upper torso from side to side as you step.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-lateral-walk.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'hanging_leg_raise',
    exerciseName: 'Hanging Leg Raise',
    description: 'Hanging Leg Raise is a core exercise using pull up bar.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Hang from a pull-up bar with a shoulder-width overhand grip, straight arms, and your legs extended straight down together.',
        'Engage your lats slightly to stabilize your torso and brace your core.',
        'Raise both legs together toward horizontal, curling your pelvis upward only as far as you can control without swinging.',
        'Lower your legs slowly back to the starting hang with full control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Avoid swinging your torso backward to throw your legs up with momentum.',
        'Pause briefly at the bottom hang if your body starts to sway.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/hanging-leg-raise.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'bicycle_crunch',
    exerciseName: 'Bicycle Crunch',
    description: 'Bicycle Crunch is a core exercise using bodyweight.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Lie flat on your back with your knees bent over your hips, shins parallel to the floor, and fingertips resting lightly behind your ears.',
        'Brace your abs and lift your shoulder blades smoothly off the floor.',
        'Rotate one shoulder toward your opposite bent knee while extending your other leg straight out just above the floor.',
        'Switch smoothly through center toward the opposite side, continuing to alternate sides in a controlled pedaling rhythm.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Rotate through your rib cage while letting your hands support your head without pulling on your neck.',
        'Move with steady control rather than racing through floppy, rushed kicks.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/bicycle-crunch.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'russian_twist',
    exerciseName: 'Russian Twist',
    description: 'Russian Twist is a core exercise using bodyweight.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: [],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Sit with your knees bent, heels on the floor and hands clasped in front of your chest.',
        'Lean back from the hips until you feel your abdominals engage while your back stays long.',
        'Rotate your rib cage and shoulders smoothly to one side to reach your hands toward the floor beside your hip.',
        'Twist smoothly back through center to the opposite hip, alternating sides on each repetition.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Turn your chest and shoulders with your hands rather than merely swinging your arms from side to side.',
        'Keep your feet still as you turn your rib cage.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/russian-twist.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'side_plank',
    exerciseName: 'Side Plank',
    description: 'Side Plank is a core exercise using bodyweight.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Glutes'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Lie on one side on the floor with your bottom elbow positioned directly beneath your shoulder, forearm pointing forward, and feet stacked or staggered.',
        'Press your forearm and the side of your lower foot into the floor to lift your hips in line with your shoulders and ankles.',
        'Rest your top hand on your hip or reach it straight toward the ceiling while keeping your chest open.',
        'Hold the elevated alignment steadily for the target duration on one side, then lower gently and switch sides.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Do not let your hips sag toward the floor or rotate forward.',
        'Push the floor firmly away with your bottom forearm so your shoulder stays strong and packed.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/side-plank.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'dead_bug',
    exerciseName: 'Dead Bug',
    description: 'Dead Bug is a core exercise using bodyweight.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Lie on your back with arms extended toward the ceiling and hips and knees bent at right angles.',
        'Exhale gently and press your lower back firmly against the floor to brace your core.',
        'Slowly reach one arm behind you while extending the opposite leg toward the floor.',
        'Draw both limbs back to center with control and alternate sides.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Shorten your reach if your lower back starts to arch off the floor.',
        'Move slowly and keep the stationary arm and knee still over your torso.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/dead-bug.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_reverse_crunch',
    exerciseName: 'Cable Reverse Crunch',
    description: 'Cable Reverse Crunch is a core exercise using cable.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.isolation,
    instructions: [
        'Lie face up with your feet toward a low pulley and the rope running between your legs.',
        'Hold the rope ends above your chest and bend your knees.',
        'Keep your hands still and curl your pelvis off the floor as you draw your knees toward your chest.',
        'Roll your pelvis back down and extend your legs toward the pulley under control.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep a slight bend in your knees and stop extending your legs before your lower back arches.',
        'Curl your pelvis with your abs instead of swinging your legs using momentum.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-reverse-crunch.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'cable_pallof_press',
    exerciseName: 'Cable Pallof Press',
    description: 'Cable Pallof Press is a core exercise using cable.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Shoulders'],
    equipmentRequirements: ExerciseEquipment.cable,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand side-on to a chest-height pulley and hold its handle against your sternum with both hands.',
        'Extend your arms straight ahead while keeping your chest facing forward.',
        'Draw your hands back to your sternum.',
        'Switch sides and repeat the movement.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Keep your hips and shoulders square against the sideways pull.',
        'Pause briefly with your arms fully extended and exhale to brace your core.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/cable-pallof-press.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'band_woodchop',
    exerciseName: 'Band Woodchop',
    description: 'Band Woodchop is a core exercise using resistance band.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Shoulders'],
    equipmentRequirements: ExerciseEquipment.resistanceBand,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.compound,
    instructions: [
        'Anchor a resistance band above head height, stand sideways to the anchor, and grip the band with both hands extended toward the anchor.',
        'Set your feet slightly wider than shoulder width and brace your core with your arms mostly straight.',
        'Pull the band diagonally down and across your torso toward your opposite hip while rotating your chest and pivoting your back foot.',
        'Return smoothly along the same diagonal arc under control, then turn around to repeat on the opposite side.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Drive the diagonal chop through your hips and obliques while keeping your arms long.',
        'Control the return slowly so the band does not snap your torso back toward the anchor.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/band-woodchop.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'reverse_crunch',
    exerciseName: 'Reverse Crunch',
    description: 'Reverse Crunch is a core exercise using bodyweight.',
    primaryMuscleGroups: ['Core'],
    secondaryMuscleGroups: ['Legs'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.bodyweight,
    instructions: [
        'Lie on your back with arms by your sides, knees above your hips and shins parallel to the floor.',
        'Brace your abs firmly and exhale as you curl your knees toward your chest while rolling your hips and tailbone smoothly off the floor.',
        'Pause briefly at the top with your lower abs contracted tightly.',
        'Unroll your spine and lower your hips slowly back to the floor without letting your feet drop all the way down.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Avoid swinging your legs upward with momentum; focus on peeling your tailbone off the floor using your abs.',
        'Keep your head and shoulders relaxed down against the floor throughout the movement.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/reverse-crunch.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'kettlebell_swing',
    exerciseName: 'Kettlebell Swing',
    description: 'Kettlebell Swing is a legs exercise using kettlebell.',
    primaryMuscleGroups: ['Glutes', 'Legs'],
    secondaryMuscleGroups: ['Forearms', 'Back'],
    equipmentRequirements: ExerciseEquipment.kettlebell,
    difficulty: ExerciseDifficulty.intermediate,
    category: ExerciseCategory.compound,
    instructions: [
        'Stand just behind the bell with your feet outside hip width and hinge at the hips to grasp the handle with both hands.',
        'Hike the kettlebell firmly back between your upper thighs while packing your lats down.',
        'Snap your hips powerfully forward and squeeze your glutes and abs to project the kettlebell forward up to roughly chest height with straight arms.',
        'Let the bell fall and hinge as it reaches your thighs.',
        'To finish, guide the bell forward onto the floor after the backswing.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Perform a crisp hip hinge rather than a squat, keeping your shins nearly vertical.',
        'Avoid leaning backward at the top of the swing; stand tall in a rigid vertical plank.'
    ],
    commonMistakes: ['Allowing the knees, hips or trunk to lose a stable and controlled position.', 'Rushing the lowering phase or using momentum to finish the repetition.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/kettlebell-swing.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'burpee',
    exerciseName: 'Burpee',
    description: 'Burpee is a chest exercise using bodyweight.',
    primaryMuscleGroups: ['Chest', 'Glutes', 'Legs'],
    secondaryMuscleGroups: ['Core', 'Shoulders', 'Triceps'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.conditioning,
    instructions: [
        'Stand tall with your feet shoulder-width apart and clear space behind you.',
        'Squat down, plant your palms flat on the floor, and jump or step both feet back into a high plank.',
        'Briefly steady your shoulders over your wrists with your trunk braced and hips in line.',
        'Jump your feet forward toward your hands, spring straight upward with arms overhead, and land softly into the next repetition.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Brace your core as your feet kick back so your lower back does not sag in the plank.',
        'Land softly with bent knees and step your feet back instead of jumping if needed to keep form crisp.'
    ],
    commonMistakes: ['Using momentum instead of controlling the working range.', 'Letting the wrists, elbows or shoulders drift into an uncomfortable position.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/burpee.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
  ExerciseGuide(
    exerciseId: 'jumping_jack',
    exerciseName: 'Jumping Jack',
    description: 'Jumping Jack is a legs exercise using bodyweight.',
    primaryMuscleGroups: ['Legs'],
    secondaryMuscleGroups: ['Glutes', 'Shoulders'],
    equipmentRequirements: ExerciseEquipment.bodyweight,
    difficulty: ExerciseDifficulty.beginner,
    category: ExerciseCategory.conditioning,
    instructions: [
        'Stand tall with your feet together and your arms resting relaxed at your sides.',
        'Jump both feet out wide to the sides while simultaneously sweeping your arms overhead until your hands nearly touch.',
        'Jump immediately back to bring your feet together as you lower your arms back to your sides.',
        'Continue moving in a crisp, continuous rhythm for the target duration.'
    ],
    breathingInstructions: 'Exhale through the working phase and inhale during the controlled return. Keep breathing steadily throughout each set.',
    formCues: [
        'Land lightly on the balls of your feet with slightly soft knees to cushion the impact.',
        'Keep your core lightly braced and avoid letting your knees cave inward when jumping out wide.'
    ],
    commonMistakes: ['Using momentum instead of maintaining the controlled body position.', 'Rushing the return or shortening the comfortable range of motion.'],
    safetyTips: const [
      'Use a range of motion and resistance you can control comfortably.',
      'Stop and adjust the movement if you feel sharp or unusual pain.',
    ],
    animationAssetPath: 'assets/3d/exercises/open_exercises/jumping-jack.gif',
    mediaType: ExerciseGuideMediaType.gif,
  ),
];
