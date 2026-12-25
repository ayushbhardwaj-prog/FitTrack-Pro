import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/exercise_set.dart';
import '../models/workout_plan.dart';
import '../models/workout_session.dart';
import '../providers/workout_provider.dart';

class GuidedWorkoutScreen extends StatefulWidget {
  final PlannedWorkoutDay plannedDay;
  final String planTitle;
  final bool returnToPlan;

  const GuidedWorkoutScreen({
    super.key,
    required this.plannedDay,
    required this.planTitle,
    this.returnToPlan = true,
  });

  @override
  State<GuidedWorkoutScreen> createState() => _GuidedWorkoutScreenState();
}

class _GuidedWorkoutScreenState extends State<GuidedWorkoutScreen> {
  late final List<List<TextEditingController>> _weightControllers;
  late final List<List<TextEditingController>> _repsControllers;
  late int _exerciseIndex;
  bool _leaveConfirmed = false;
  bool _showingLeaveDialog = false;
  bool _showingEndDialog = false;
  bool _endingWorkout = false;

  static const _encouragements = [
    'Great work! You completed every set.',
    'Strong effort! Keep that momentum going.',
    "One exercise down. You're doing great!",
    'Another step closer to your goal!',
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<WorkoutProvider>();
    final workout = provider.currentWorkout;
    _exerciseIndex = 0;
    if (workout != null) {
      var incomplete = -1;
      for (var index = 0; index < widget.plannedDay.exercises.length; index++) {
        if (index >= workout.exercises.length ||
            workout.exercises[index].sets.length < widget.plannedDay.exercises[index].targetSets) {
          incomplete = index;
          break;
        }
      }
      if (incomplete >= 0) _exerciseIndex = incomplete;
      if (incomplete < 0 && widget.plannedDay.exercises.isNotEmpty) {
        _exerciseIndex = widget.plannedDay.exercises.length - 1;
      }
    }

    _weightControllers = [];
    _repsControllers = [];
    for (var exerciseIndex = 0;
        exerciseIndex < widget.plannedDay.exercises.length;
        exerciseIndex++) {
      final plannedExercise = widget.plannedDay.exercises[exerciseIndex];
      final recordedSets = workout != null && exerciseIndex < workout.exercises.length
          ? workout.exercises[exerciseIndex].sets
          : const <ExerciseSet>[];
      _weightControllers.add(List.generate(plannedExercise.targetSets, (setIndex) {
        return TextEditingController(
          text: setIndex < recordedSets.length ? _formatWeight(recordedSets[setIndex].weight) : '',
        );
      }));
      _repsControllers.add(List.generate(plannedExercise.targetSets, (setIndex) {
        return TextEditingController(
          text: setIndex < recordedSets.length ? recordedSets[setIndex].reps.toString() : '',
        );
      }));
    }
  }

  static String _formatWeight(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toString();

  @override
  void dispose() {
    for (final controllers in [..._weightControllers, ..._repsControllers]) {
      for (final controller in controllers) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _confirmLeave() async {
    if (_showingLeaveDialog || _leaveConfirmed || _endingWorkout) return;
    _showingLeaveDialog = true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave this workout?'),
        content: const Text(
          'Completed sets are saved in your active workout. Any values in the current unfinished set will be cleared if you leave.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave Workout'),
          ),
        ],
      ),
    );
    _showingLeaveDialog = false;
    if (shouldLeave == true && mounted) {
      _leaveConfirmed = true;
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  Future<void> _endWorkout() async {
    if (_showingEndDialog || _endingWorkout) return;
    _showingEndDialog = true;
    final shouldEnd = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End Workout?'),
        content: const Text(
          'Are you sure you want to end this workout now? Your completed exercises and sets will be saved. Any unfinished set will not count as completed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Continue Workout'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End Workout'),
          ),
        ],
      ),
    );
    _showingEndDialog = false;
    if (shouldEnd != true || !mounted) return;

    setState(() => _endingWorkout = true);
    final provider = context.read<WorkoutProvider>();
    final workout = provider.currentWorkout;
    bool saved;
    try {
      saved = await provider.endPlannedWorkoutEarly();
    } on Object {
      if (!mounted) return;
      setState(() => _endingWorkout = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The workout could not be saved. Please try again.')),
      );
      return;
    }
    if (!mounted) return;
    if (!saved || workout == null) {
      setState(() => _endingWorkout = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The workout could not be ended. Please try again.')),
      );
      return;
    }

    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => PlannedWorkoutCompletionScreen(
        workout: workout,
        returnToPlan: widget.returnToPlan,
      ),
    ));
  }

  void _completeSet() {
    final planned = widget.plannedDay.exercises[_exerciseIndex];
    final provider = context.read<WorkoutProvider>();
    final workout = provider.currentWorkout;
    if (workout == null || _exerciseIndex >= workout.exercises.length) return;
    final recorded = workout.exercises[_exerciseIndex].sets.length;
    if (recorded >= planned.targetSets) return;

    final weightText = _weightControllers[_exerciseIndex][recorded].text.trim();
    final repsText = _repsControllers[_exerciseIndex][recorded].text.trim();
    final weight = double.tryParse(weightText);
    final reps = int.tryParse(repsText);
    if (weight == null || !weight.isFinite || weight < 0 || reps == null || reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a non-negative weight and positive whole-number reps.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    provider.addSetToExercise(_exerciseIndex, ExerciseSet(weight: weight, reps: reps));
  }

  Future<void> _advanceExercise() async {
    if (_exerciseIndex + 1 < widget.plannedDay.exercises.length) {
      setState(() => _exerciseIndex++);
      return;
    }

    final provider = context.read<WorkoutProvider>();
    final workout = provider.currentWorkout;
    if (workout == null || !provider.isPlannedWorkoutComplete) return;
    await provider.finishWorkout();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => PlannedWorkoutCompletionScreen(
        workout: workout,
        returnToPlan: widget.returnToPlan,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final workout = provider.currentWorkout;
    if (workout == null || widget.plannedDay.exercises.isEmpty) {
      return const Scaffold(body: Center(child: Text('This planned workout is no longer active.')));
    }

    final plannedExercise = widget.plannedDay.exercises[_exerciseIndex];
    if (_exerciseIndex >= workout.exercises.length) {
      return const Scaffold(body: Center(child: Text('Workout data is unavailable.')));
    }
    final recordedSets = workout.exercises[_exerciseIndex].sets;
    final exerciseComplete = recordedSets.length >= plannedExercise.targetSets;
    final totalPlannedSets = widget.plannedDay.exercises.fold<int>(
      0,
      (total, exercise) => total + exercise.targetSets,
    );
    final completedSetCount = workout.totalSets.clamp(0, totalPlannedSets);
    final displaySet = exerciseComplete ? plannedExercise.targetSets : recordedSets.length + 1;
    final progress = totalPlannedSets == 0 ? 0.0 : completedSetCount / totalPlannedSets;

    return PopScope<void>(
      canPop: _leaveConfirmed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.plannedDay.title),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          children: [
            Card(
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.planTitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('${widget.plannedDay.dayName} · ${widget.plannedDay.title}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text('Exercise ${_exerciseIndex + 1} of ${widget.plannedDay.exercises.length}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Icon(Icons.timer_outlined, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 19),
                    const SizedBox(width: 7),
                    Text(provider.formattedTime, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text('$completedSetCount / $totalPlannedSets sets', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ]),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ]),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(plannedExercise.name, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(plannedExercise.muscleGroup, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _targetChip(context, '${plannedExercise.targetSets} sets'),
                    _targetChip(context, 'Target: ${plannedExercise.targetReps} reps'),
                    _targetChip(context, '${plannedExercise.restSeconds}s rest'),
                  ]),
                  if (plannedExercise.instructions != null) ...[
                    const SizedBox(height: 12),
                    Text(plannedExercise.instructions!, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              child: Row(children: [
                const Expanded(child: Text('Your Sets', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                Text('Set $displaySet of ${plannedExercise.targetSets}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
              ]),
            ),
            _setTable(plannedExercise, recordedSets),
            if (exerciseComplete) _achievementPanel(plannedExercise.targetSets),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).viewInsets.bottom > 0 ? 6 : 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                height: 54,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _endingWorkout ? null : (exerciseComplete ? _advanceExercise : _completeSet),
                  icon: Icon(exerciseComplete
                      ? (_exerciseIndex + 1 == widget.plannedDay.exercises.length ? Icons.flag_outlined : Icons.arrow_forward)
                      : Icons.check_circle_outline),
                  label: Text(exerciseComplete
                      ? (_exerciseIndex + 1 == widget.plannedDay.exercises.length ? 'Finish Workout' : 'Next Exercise')
                      : 'Complete Set & Next'),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _endingWorkout ? null : _endWorkout,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('End Workout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    side: BorderSide(color: Theme.of(context).colorScheme.error),
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _setTable(PlannedExercise planned, List<ExerciseSet> recorded) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 410,
            child: Column(children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(children: [
                  SizedBox(width: 42, child: Text('SET', style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width: 120, child: Text('WEIGHT (KG)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width: 90, child: Text('REPS', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                  SizedBox(width: 110, child: Text('STATUS', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                ]),
              ),
              for (var setIndex = 0; setIndex < planned.targetSets; setIndex++)
                _setRow(context, recorded, setIndex),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _setRow(BuildContext context, List<ExerciseSet> recorded, int setIndex) {
    final isComplete = setIndex < recorded.length;
    final isCurrent = !isComplete && setIndex == recorded.length;
    final status = isComplete ? 'Completed' : (isCurrent ? 'Current' : 'Upcoming');
    final colors = Theme.of(context).colorScheme;
    final color = isComplete ? Colors.green : (isCurrent ? colors.primary : colors.onSurfaceVariant);

    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: isComplete ? Colors.green.withOpacity(.08) : (isCurrent ? colors.primaryContainer.withOpacity(.45) : Colors.transparent),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCurrent ? colors.primary : Colors.transparent),
      ),
      child: Row(children: [
        SizedBox(width: 42, child: Text('${setIndex + 1}', style: const TextStyle(fontWeight: FontWeight.bold))),
        SizedBox(
          width: 120,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: TextField(
              controller: _weightControllers[_exerciseIndex][setIndex],
              readOnly: !isCurrent,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '0.0', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12)),
            ),
          ),
        ),
        SizedBox(
          width: 90,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: TextField(
              controller: _repsControllers[_exerciseIndex][setIndex],
              readOnly: !isCurrent,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: '0', isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12)),
            ),
          ),
        ),
        SizedBox(
          width: 110,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
              child: Text(status, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _achievementPanel(int completedSets) {
    final message = _encouragements[_exerciseIndex % _encouragements.length];
    return Card(
      color: Colors.green.withOpacity(.10),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.celebration_outlined, color: Colors.green, size: 30),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Exercise Completed!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('$completedSets sets completed · $message'),
          ])),
        ]),
      ),
    );
  }

  Widget _targetChip(BuildContext context, String label) => Chip(
        label: Text(label),
        visualDensity: VisualDensity.compact,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      );
}

class PlannedWorkoutCompletionScreen extends StatelessWidget {
  final WorkoutSession workout;
  final bool returnToPlan;

  const PlannedWorkoutCompletionScreen({
    super.key,
    required this.workout,
    this.returnToPlan = true,
  });

  @override
  Widget build(BuildContext context) {
    final duration = workout.endTime?.difference(workout.startTime) ?? Duration.zero;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    final durationLabel = hours > 0
        ? '${hours}h ${minutes}m'
        : (minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s');
    final endedEarly = workout.endedEarly;
    final completedExerciseLabel = endedEarly
        ? '${workout.completedExercises} of ${workout.expectedExerciseCount}'
        : '${workout.completedExercises}';
    final completedSetLabel = endedEarly
        ? '${workout.totalSets} of ${workout.expectedSetCount}'
        : '${workout.totalSets}';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: (endedEarly ? Colors.orange : Colors.blue).withOpacity(.12),
                  child: Icon(
                    endedEarly ? Icons.stop_circle_outlined : Icons.emoji_events_outlined,
                    color: endedEarly ? Colors.orange.shade800 : Colors.blue,
                    size: 48,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  endedEarly ? 'Workout Ended' : 'Workout Completed!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  endedEarly
                      ? 'You completed ${workout.completedExercises} of ${workout.expectedExerciseCount} exercises. That is still progress! Every session counts.'
                      : 'Fantastic work! Every workout counts. Keep showing up!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 22),
                Text(workout.day, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(children: [
                      _statRow('Exercises completed', completedExerciseLabel),
                      const Divider(height: 22),
                      _statRow('Sets completed', completedSetLabel),
                      const Divider(height: 22),
                      _statRow('Training duration', durationLabel),
                      const Divider(height: 22),
                      _statRow('Volume', '${workout.totalVolume.toStringAsFixed(0)} kg'),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 7),
                  Text(
                    endedEarly ? 'Ended early · saved to workout history' : 'Session saved to workout history',
                    style: TextStyle(color: endedEarly ? Colors.orange.shade800 : Colors.green.shade700, fontWeight: FontWeight.w600),
                  ),
                ]),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (returnToPlan) {
                        Navigator.of(context).pop();
                      } else {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: Text(returnToPlan ? 'Finish & Return to Plan' : 'Finish & Return'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) => Row(children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ]);
}
