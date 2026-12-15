import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout_session.dart';
import '../providers/workout_provider.dart';

class CurrentWorkoutCard extends StatelessWidget {
  final WorkoutSession workout;
  final VoidCallback onFinish;
  final bool showFinishButton;

  const CurrentWorkoutCard({
    super.key,
    required this.workout,
    required this.onFinish,
    this.showFinishButton = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) => Card(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.primary,
                child: const Icon(Icons.fitness_center),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Current Workout', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
                  Text(workout.day.toUpperCase(), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ]),
              ),
              Chip(label: Text('${workout.totalExercises} exercises')),
            ]),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(child: _WorkoutStat(icon: Icons.timer_outlined, label: 'Duration', value: provider.formattedTime)),
              const SizedBox(width: 10),
              Expanded(child: _WorkoutStat(icon: Icons.local_fire_department_outlined, label: 'Calories', value: '${provider.caloriesBurned}')),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _WorkoutStat(icon: Icons.layers_outlined, label: 'Sets', value: '${workout.totalSets}')),
              const SizedBox(width: 10),
              Expanded(child: _WorkoutStat(icon: Icons.monitor_weight_outlined, label: 'Volume', value: '${workout.totalVolume.toStringAsFixed(0)} kg')),
            ]),
            if (showFinishButton) ...[
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onFinish,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Finish Workout'),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _WorkoutStat extends StatelessWidget {
  const _WorkoutStat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        Icon(icon, color: colors.primary, size: 20),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}
