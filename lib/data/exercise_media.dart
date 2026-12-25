/// Crosswalk from FitTrack catalog IDs to Open Exercises Dataset GIFs.
///
/// Keep this mapping separate from guide content so media matches can be
/// audited and updated without changing exercise instructions.
class ExerciseMediaMatch {
  final String datasetExerciseId;
  final String assetPath;

  const ExerciseMediaMatch(this.datasetExerciseId, this.assetPath);
}

const Map<String, ExerciseMediaMatch> openExerciseMediaByFitTrackId = {
  'bench_press': ExerciseMediaMatch('barbell-bench-press', 'assets/3d/exercises/open_exercises/barbell-bench-press.gif'),
  'incline_bench_press': ExerciseMediaMatch('barbell-incline-bench-press', 'assets/3d/exercises/open_exercises/barbell-incline-bench-press.gif'),
  'decline_bench_press': ExerciseMediaMatch('barbell-decline-bench-press', 'assets/3d/exercises/open_exercises/barbell-decline-bench-press.gif'),
  'flat_dumbbell_press': ExerciseMediaMatch('dumbbell-bench-press', 'assets/3d/exercises/open_exercises/dumbbell-bench-press.gif'),
  'incline_dumbbell_press': ExerciseMediaMatch('dumbbell-incline-bench-press', 'assets/3d/exercises/open_exercises/dumbbell-incline-bench-press.gif'),
  'chest_press_machine': ExerciseMediaMatch('machine-chest-press', 'assets/3d/exercises/open_exercises/machine-chest-press.gif'),
  'cable_fly': ExerciseMediaMatch('cable-standing-chest-fly', 'assets/3d/exercises/open_exercises/cable-standing-chest-fly.gif'),
  'pec_deck': ExerciseMediaMatch('pec-deck-fly', 'assets/3d/exercises/open_exercises/pec-deck-fly.gif'),
  'dips': ExerciseMediaMatch('chest-dip', 'assets/3d/exercises/open_exercises/chest-dip.gif'),
  'wide_grip_lat_pulldown': ExerciseMediaMatch('lat-pulldown', 'assets/3d/exercises/open_exercises/lat-pulldown.gif'),
  'close_grip_lat_pulldown': ExerciseMediaMatch('neutral-grip-lat-pulldown', 'assets/3d/exercises/open_exercises/neutral-grip-lat-pulldown.gif'),
  'seated_cable_row': ExerciseMediaMatch('cable-seated-row', 'assets/3d/exercises/open_exercises/cable-seated-row.gif'),
  'chest_supported_row': ExerciseMediaMatch('machine-seated-row', 'assets/3d/exercises/open_exercises/machine-seated-row.gif'),
  't_bar_row': ExerciseMediaMatch('barbell-t-bar-row', 'assets/3d/exercises/open_exercises/barbell-t-bar-row.gif'),
  'barbell_row': ExerciseMediaMatch('barbell-bent-over-row', 'assets/3d/exercises/open_exercises/barbell-bent-over-row.gif'),
  'one_arm_dumbbell_row': ExerciseMediaMatch('dumbbell-single-arm-row', 'assets/3d/exercises/open_exercises/dumbbell-single-arm-row.gif'),
  'deadlift': ExerciseMediaMatch('barbell-deadlift', 'assets/3d/exercises/open_exercises/barbell-deadlift.gif'),
  'pull_ups': ExerciseMediaMatch('pull-up', 'assets/3d/exercises/open_exercises/pull-up.gif'),
  'shoulder_press': ExerciseMediaMatch('barbell-overhead-press', 'assets/3d/exercises/open_exercises/barbell-overhead-press.gif'),
  'machine_shoulder_press': ExerciseMediaMatch('machine-shoulder-press', 'assets/3d/exercises/open_exercises/machine-shoulder-press.gif'),
  'arnold_press': ExerciseMediaMatch('dumbbell-arnold-press', 'assets/3d/exercises/open_exercises/dumbbell-arnold-press.gif'),
  'lateral_raise': ExerciseMediaMatch('dumbbell-lateral-raise', 'assets/3d/exercises/open_exercises/dumbbell-lateral-raise.gif'),
  'cable_lateral_raise': ExerciseMediaMatch('cable-lateral-raise', 'assets/3d/exercises/open_exercises/cable-lateral-raise.gif'),
  'rear_delt_fly': ExerciseMediaMatch('dumbbell-reverse-fly', 'assets/3d/exercises/open_exercises/dumbbell-reverse-fly.gif'),
  'face_pull': ExerciseMediaMatch('cable-face-pull', 'assets/3d/exercises/open_exercises/cable-face-pull.gif'),
  'barbell_curl': ExerciseMediaMatch('barbell-curl', 'assets/3d/exercises/open_exercises/barbell-curl.gif'),
  'ez_bar_curl': ExerciseMediaMatch('ez-bar-curl', 'assets/3d/exercises/open_exercises/ez-bar-curl.gif'),
  'hammer_curl': ExerciseMediaMatch('dumbbell-hammer-curl', 'assets/3d/exercises/open_exercises/dumbbell-hammer-curl.gif'),
  'dumbbell_overhead_triceps_extension': ExerciseMediaMatch('dumbbell-overhead-triceps-extension', 'assets/3d/exercises/open_exercises/dumbbell-overhead-triceps-extension.gif'),
  'preacher_curl': ExerciseMediaMatch('barbell-preacher-curl', 'assets/3d/exercises/open_exercises/barbell-preacher-curl.gif'),
  'cable_curl': ExerciseMediaMatch('cable-curl', 'assets/3d/exercises/open_exercises/cable-curl.gif'),
  'rope_pushdown': ExerciseMediaMatch('cable-rope-triceps-pushdown', 'assets/3d/exercises/open_exercises/cable-rope-triceps-pushdown.gif'),
  'straight_bar_pushdown': ExerciseMediaMatch('cable-triceps-pushdown', 'assets/3d/exercises/open_exercises/cable-triceps-pushdown.gif'),
  'overhead_rope_extension': ExerciseMediaMatch('cable-overhead-triceps-extension', 'assets/3d/exercises/open_exercises/cable-overhead-triceps-extension.gif'),
  'skull_crushers': ExerciseMediaMatch('barbell-lying-triceps-extension', 'assets/3d/exercises/open_exercises/barbell-lying-triceps-extension.gif'),
  'close_grip_bench_press': ExerciseMediaMatch('barbell-close-grip-bench-press', 'assets/3d/exercises/open_exercises/barbell-close-grip-bench-press.gif'),
  'squat': ExerciseMediaMatch('barbell-back-squat', 'assets/3d/exercises/open_exercises/barbell-back-squat.gif'),
  'dumbbell_goblet_squat': ExerciseMediaMatch('dumbbell-goblet-squat', 'assets/3d/exercises/open_exercises/dumbbell-goblet-squat.gif'),
  'dumbbell_romanian_deadlift': ExerciseMediaMatch('dumbbell-romanian-deadlift', 'assets/3d/exercises/open_exercises/dumbbell-romanian-deadlift.gif'),
  'dumbbell_calf_raise': ExerciseMediaMatch('dumbbell-standing-calf-raise', 'assets/3d/exercises/open_exercises/dumbbell-standing-calf-raise.gif'),
  'hack_squat': ExerciseMediaMatch('hack-squat', 'assets/3d/exercises/open_exercises/hack-squat.gif'),
  'leg_press': ExerciseMediaMatch('leg-press', 'assets/3d/exercises/open_exercises/leg-press.gif'),
  'romanian_deadlift': ExerciseMediaMatch('barbell-romanian-deadlift', 'assets/3d/exercises/open_exercises/barbell-romanian-deadlift.gif'),
  'leg_extension': ExerciseMediaMatch('leg-extension', 'assets/3d/exercises/open_exercises/leg-extension.gif'),
  'seated_leg_curl': ExerciseMediaMatch('seated-leg-curl', 'assets/3d/exercises/open_exercises/seated-leg-curl.gif'),
  'standing_calf_raise': ExerciseMediaMatch('machine-standing-calf-raise', 'assets/3d/exercises/open_exercises/machine-standing-calf-raise.gif'),
  'crunch': ExerciseMediaMatch('crunch', 'assets/3d/exercises/open_exercises/crunch.gif'),
  'cable_crunch': ExerciseMediaMatch('cable-kneeling-crunch', 'assets/3d/exercises/open_exercises/cable-kneeling-crunch.gif'),
  'plank': ExerciseMediaMatch('plank', 'assets/3d/exercises/open_exercises/plank.gif'),
  'push_up': ExerciseMediaMatch('push-up', 'assets/3d/exercises/open_exercises/push-up.gif'),
  'diamond_push_up': ExerciseMediaMatch('diamond-push-up', 'assets/3d/exercises/open_exercises/diamond-push-up.gif'),
  'pike_push_up': ExerciseMediaMatch('pike-push-up', 'assets/3d/exercises/open_exercises/pike-push-up.gif'),
  'bodyweight_squat': ExerciseMediaMatch('bodyweight-squat', 'assets/3d/exercises/open_exercises/bodyweight-squat.gif'),
  'reverse_lunge': ExerciseMediaMatch('reverse-lunge', 'assets/3d/exercises/open_exercises/reverse-lunge.gif'),
  'glute_bridge': ExerciseMediaMatch('glute-bridge', 'assets/3d/exercises/open_exercises/glute-bridge.gif'),
  'superman': ExerciseMediaMatch('superman', 'assets/3d/exercises/open_exercises/superman.gif'),
  'mountain_climbers': ExerciseMediaMatch('mountain-climber', 'assets/3d/exercises/open_exercises/mountain-climber.gif'),

  'dumbbell_fly': ExerciseMediaMatch(
    'dumbbell-fly',
    'assets/3d/exercises/open_exercises/dumbbell-fly.gif',
  ),
  'machine_incline_chest_press': ExerciseMediaMatch(
    'machine-incline-chest-press',
    'assets/3d/exercises/open_exercises/machine-incline-chest-press.gif',
  ),
  'incline_push_up': ExerciseMediaMatch(
    'incline-push-up',
    'assets/3d/exercises/open_exercises/incline-push-up.gif',
  ),
  'decline_push_up': ExerciseMediaMatch(
    'decline-push-up',
    'assets/3d/exercises/open_exercises/decline-push-up.gif',
  ),
  'dumbbell_pullover': ExerciseMediaMatch(
    'dumbbell-pullover',
    'assets/3d/exercises/open_exercises/dumbbell-pullover.gif',
  ),
  'band_seated_chest_press': ExerciseMediaMatch(
    'band-seated-chest-press',
    'assets/3d/exercises/open_exercises/band-seated-chest-press.gif',
  ),
  'cable_single_arm_lat_pulldown': ExerciseMediaMatch(
    'cable-single-arm-lat-pulldown',
    'assets/3d/exercises/open_exercises/cable-single-arm-lat-pulldown.gif',
  ),
  'cable_straight_arm_pulldown': ExerciseMediaMatch(
    'cable-straight-arm-pulldown',
    'assets/3d/exercises/open_exercises/cable-straight-arm-pulldown.gif',
  ),
  'machine_high_row': ExerciseMediaMatch(
    'machine-high-row',
    'assets/3d/exercises/open_exercises/machine-high-row.gif',
  ),
  'cable_seated_high_row': ExerciseMediaMatch(
    'cable-seated-high-row',
    'assets/3d/exercises/open_exercises/cable-seated-high-row.gif',
  ),
  'barbell_shrug': ExerciseMediaMatch(
    'barbell-shrug',
    'assets/3d/exercises/open_exercises/barbell-shrug.gif',
  ),
  'band_seated_row': ExerciseMediaMatch(
    'band-seated-row',
    'assets/3d/exercises/open_exercises/band-seated-row.gif',
  ),
  'reverse_pec_deck_fly': ExerciseMediaMatch(
    'reverse-pec-deck-fly',
    'assets/3d/exercises/open_exercises/reverse-pec-deck-fly.gif',
  ),
  'barbell_upright_row': ExerciseMediaMatch(
    'barbell-upright-row',
    'assets/3d/exercises/open_exercises/barbell-upright-row.gif',
  ),
  'dumbbell_front_raise': ExerciseMediaMatch(
    'dumbbell-front-raise',
    'assets/3d/exercises/open_exercises/dumbbell-front-raise.gif',
  ),
  'band_lateral_raise': ExerciseMediaMatch(
    'band-lateral-raise',
    'assets/3d/exercises/open_exercises/band-lateral-raise.gif',
  ),
  'cable_rear_delt_row': ExerciseMediaMatch(
    'cable-rear-delt-row',
    'assets/3d/exercises/open_exercises/cable-rear-delt-row.gif',
  ),
  'dumbbell_incline_curl': ExerciseMediaMatch(
    'dumbbell-incline-curl',
    'assets/3d/exercises/open_exercises/dumbbell-incline-curl.gif',
  ),
  'dumbbell_concentration_curl': ExerciseMediaMatch(
    'dumbbell-concentration-curl',
    'assets/3d/exercises/open_exercises/dumbbell-concentration-curl.gif',
  ),
  'cable_incline_curl': ExerciseMediaMatch(
    'cable-incline-curl',
    'assets/3d/exercises/open_exercises/cable-incline-curl.gif',
  ),
  'barbell_reverse_curl': ExerciseMediaMatch(
    'barbell-reverse-curl',
    'assets/3d/exercises/open_exercises/barbell-reverse-curl.gif',
  ),
  'cable_single_arm_triceps_pushdown': ExerciseMediaMatch(
    'cable-single-arm-triceps-pushdown',
    'assets/3d/exercises/open_exercises/cable-single-arm-triceps-pushdown.gif',
  ),
  'dumbbell_triceps_kickback': ExerciseMediaMatch(
    'dumbbell-triceps-kickback',
    'assets/3d/exercises/open_exercises/dumbbell-triceps-kickback.gif',
  ),
  'band_overhead_triceps_extension': ExerciseMediaMatch(
    'band-overhead-triceps-extension',
    'assets/3d/exercises/open_exercises/band-overhead-triceps-extension.gif',
  ),
  'barbell_behind_the_back_wrist_curl': ExerciseMediaMatch(
    'barbell-behind-the-back-wrist-curl',
    'assets/3d/exercises/open_exercises/barbell-behind-the-back-wrist-curl.gif',
  ),
  'barbell_reverse_wrist_curl': ExerciseMediaMatch(
    'barbell-reverse-wrist-curl',
    'assets/3d/exercises/open_exercises/barbell-reverse-wrist-curl.gif',
  ),
  'band_wrist_curl': ExerciseMediaMatch(
    'band-wrist-curl',
    'assets/3d/exercises/open_exercises/band-wrist-curl.gif',
  ),
  'barbell_front_squat': ExerciseMediaMatch(
    'barbell-front-squat',
    'assets/3d/exercises/open_exercises/barbell-front-squat.gif',
  ),
  'dumbbell_bulgarian_split_squat': ExerciseMediaMatch(
    'dumbbell-bulgarian-split-squat',
    'assets/3d/exercises/open_exercises/dumbbell-bulgarian-split-squat.gif',
  ),
  'dumbbell_step_up': ExerciseMediaMatch(
    'dumbbell-step-up',
    'assets/3d/exercises/open_exercises/dumbbell-step-up.gif',
  ),
  'lying_leg_curl': ExerciseMediaMatch(
    'lying-leg-curl',
    'assets/3d/exercises/open_exercises/lying-leg-curl.gif',
  ),
  'dumbbell_walking_lunge': ExerciseMediaMatch(
    'dumbbell-walking-lunge',
    'assets/3d/exercises/open_exercises/dumbbell-walking-lunge.gif',
  ),
  'seated_calf_raise': ExerciseMediaMatch(
    'seated-calf-raise',
    'assets/3d/exercises/open_exercises/seated-calf-raise.gif',
  ),
  'machine_hip_abduction': ExerciseMediaMatch(
    'machine-hip-abduction',
    'assets/3d/exercises/open_exercises/machine-hip-abduction.gif',
  ),
  'barbell_sumo_deadlift': ExerciseMediaMatch(
    'barbell-sumo-deadlift',
    'assets/3d/exercises/open_exercises/barbell-sumo-deadlift.gif',
  ),
  'barbell_hip_thrust': ExerciseMediaMatch(
    'barbell-hip-thrust',
    'assets/3d/exercises/open_exercises/barbell-hip-thrust.gif',
  ),
  'band_glute_kickback': ExerciseMediaMatch(
    'band-glute-kickback',
    'assets/3d/exercises/open_exercises/band-glute-kickback.gif',
  ),
  'cable_glute_kickback': ExerciseMediaMatch(
    'cable-glute-kickback',
    'assets/3d/exercises/open_exercises/cable-glute-kickback.gif',
  ),
  'glute_ham_raise': ExerciseMediaMatch(
    'glute-ham-raise',
    'assets/3d/exercises/open_exercises/glute-ham-raise.gif',
  ),
  'band_lateral_walk': ExerciseMediaMatch(
    'band-lateral-walk',
    'assets/3d/exercises/open_exercises/band-lateral-walk.gif',
  ),
  'hanging_leg_raise': ExerciseMediaMatch(
    'hanging-leg-raise',
    'assets/3d/exercises/open_exercises/hanging-leg-raise.gif',
  ),
  'bicycle_crunch': ExerciseMediaMatch(
    'bicycle-crunch',
    'assets/3d/exercises/open_exercises/bicycle-crunch.gif',
  ),
  'russian_twist': ExerciseMediaMatch(
    'russian-twist',
    'assets/3d/exercises/open_exercises/russian-twist.gif',
  ),
  'side_plank': ExerciseMediaMatch(
    'side-plank',
    'assets/3d/exercises/open_exercises/side-plank.gif',
  ),
  'dead_bug': ExerciseMediaMatch(
    'dead-bug',
    'assets/3d/exercises/open_exercises/dead-bug.gif',
  ),
  'cable_reverse_crunch': ExerciseMediaMatch(
    'cable-reverse-crunch',
    'assets/3d/exercises/open_exercises/cable-reverse-crunch.gif',
  ),
  'cable_pallof_press': ExerciseMediaMatch(
    'cable-pallof-press',
    'assets/3d/exercises/open_exercises/cable-pallof-press.gif',
  ),
  'band_woodchop': ExerciseMediaMatch(
    'band-woodchop',
    'assets/3d/exercises/open_exercises/band-woodchop.gif',
  ),
  'reverse_crunch': ExerciseMediaMatch(
    'reverse-crunch',
    'assets/3d/exercises/open_exercises/reverse-crunch.gif',
  ),
  'kettlebell_swing': ExerciseMediaMatch(
    'kettlebell-swing',
    'assets/3d/exercises/open_exercises/kettlebell-swing.gif',
  ),
  'burpee': ExerciseMediaMatch(
    'burpee',
    'assets/3d/exercises/open_exercises/burpee.gif',
  ),
  'jumping_jack': ExerciseMediaMatch(
    'jumping-jack',
    'assets/3d/exercises/open_exercises/jumping-jack.gif',
  ),
};
