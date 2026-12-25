import 'package:flutter/material.dart';

import '../models/fitness_goals.dart';
import '../models/workout_activity_summary.dart';

class DailyActivityRings extends StatelessWidget {
  const DailyActivityRings({
    super.key,
    required this.summary,
    required this.goals,
  });

  final WorkoutActivitySummary summary;
  final FitnessGoals goals;

  @override
  Widget build(BuildContext context) {
    final minutes = summary.totalDurationSeconds / 60;
    final durationLabel = summary.workoutsWithDuration == 0
        ? (summary.totalWorkouts == 0 ? '0 min' : 'Not recorded')
        : '${minutes.toStringAsFixed(minutes == minutes.roundToDouble() ? 0 : 1)} min';
    final workoutComplete = summary.completedWorkouts > 0;
    final caloriesDone = summary.totalCalories >= goals.dailyCalories;
    final minutesDone = minutes >= goals.dailyWorkoutMinutes;
    final colors = Theme.of(context).colorScheme;
    final rings = [
      _RingMetric(
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFF97316),
        label: 'Calories',
        current: summary.totalCalories.toString(),
        target: '${goals.dailyCalories} kcal target',
        fraction: summary.totalCalories / goals.dailyCalories,
        done: caloriesDone,
      ),
      _RingMetric(
        icon: Icons.timer_outlined,
        color: const Color(0xFF3B82F6),
        label: 'Workout time',
        current: durationLabel,
        target: '${goals.dailyWorkoutMinutes} min target',
        fraction: minutes / goals.dailyWorkoutMinutes,
        done: minutesDone,
      ),
      _RingMetric(
        icon: workoutComplete ? Icons.check_rounded : Icons.fitness_center_rounded,
        color: const Color(0xFF16A36A),
        label: 'Workout goal',
        current: workoutComplete ? 'Completed' : 'Remaining',
        target: '${summary.completedWorkouts} complete today',
        fraction: workoutComplete ? 1 : 0,
        done: workoutComplete,
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.track_changes_rounded, color: colors.primary),
              const SizedBox(width: 9),
              Expanded(child: Text('Daily Activity', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
              Text('Today', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: colors.onSurfaceVariant)),
            ]),
            const SizedBox(height: 17),
            LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth >= 570) {
                return Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: rings);
              }
              return Wrap(alignment: WrapAlignment.spaceAround, spacing: 10, runSpacing: 18, children: rings);
            }),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: .48),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(children: [
                Icon(
                  caloriesDone && minutesDone && workoutComplete
                      ? Icons.celebration_outlined
                      : Icons.insights_outlined,
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    caloriesDone && minutesDone && workoutComplete
                        ? 'All your daily activity targets are reached. Great work!'
                        : summary.totalWorkouts == 0
                        ? 'Saved workout activity will appear here. Starting a workout alone does not count as completed activity.'
                        : '${summary.completedWorkouts} completed${summary.partialWorkouts > 0 ? ' · ${summary.partialWorkouts} ended early' : ''}. Partial sessions contribute their recorded activity.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingMetric extends StatelessWidget {
  const _RingMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.current,
    required this.target,
    required this.fraction,
    required this.done,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String current;
  final String target;
  final double fraction;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final boundedFraction = fraction.clamp(0.0, 1.0).toDouble();
    return SizedBox(
      width: 140,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: '$label, $current, $target, ${(boundedFraction * 100).round()} percent',
            child: SizedBox(
              width: 92,
              height: 92,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: boundedFraction,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: color.withValues(alpha: .14),
                    color: color,
                  ),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(done ? Icons.check_rounded : icon, color: color, size: 22),
                  Text('${(boundedFraction * 100).round()}%', style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 9),
          Text(label, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(current, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w800)),
          Text(target, textAlign: TextAlign.center, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
