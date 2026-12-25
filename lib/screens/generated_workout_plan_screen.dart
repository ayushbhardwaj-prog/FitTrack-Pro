import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout_plan.dart';
import '../models/workout_preferences.dart';
import '../providers/workout_provider.dart';
import '../services/workout_recommendation_engine.dart';
import 'guided_workout_screen.dart';
import 'workout_screen.dart';

class GeneratedWorkoutPlanScreen extends StatelessWidget {
  final WorkoutPlan plan;

  const GeneratedWorkoutPlanScreen({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final preferences = plan.preferences;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Workout Plan'),
        actions: [
          IconButton(
            tooltip: 'Regenerate plan',
            onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
              builder: (_) => GeneratedWorkoutPlanScreen(
                plan: const WorkoutRecommendationEngine().generate(preferences),
              ),
            )),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary, size: 30),
                const SizedBox(height: 12),
                Text(plan.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _summaryLine(context, 'Goal', preferences.fitnessGoal.label),
                _summaryLine(context, 'Experience', preferences.experienceLevel.label),
                _summaryLine(context, 'Schedule', preferences.trainingDays.label),
                _summaryLine(context, 'Equipment', preferences.equipment.label),
                _summaryLine(context, 'Session target', preferences.sessionDuration.label),
              ]),
            ),
          ),
          if (preferences.fitnessGoal == FitnessGoal.loseFat)
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text('This plan supports regular strength training. A workout plan by itself does not guarantee fat loss.', style: TextStyle(fontSize: 13)),
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text('Your Week', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ),
          ...plan.days.map((day) => _dayCard(context, day)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.tune),
            label: const Text('Edit Preferences'),
          ),
        ],
      ),
    );
  }

  Widget _summaryLine(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Row(children: [
          SizedBox(width: 112, child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant))),
          Expanded(child: Text(value, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600))),
        ]),
      );

  Widget _dayCard(BuildContext context, PlannedWorkoutDay day) {
    final isRest = day.isRestDay;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(children: [
        ListTile(
          onTap: isRest
              ? null
              : () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => PlannedWorkoutDetailsScreen(day: day),
                  )),
          leading: CircleAvatar(
            backgroundColor: isRest ? Theme.of(context).colorScheme.surfaceContainerHighest : Theme.of(context).colorScheme.primaryContainer,
            foregroundColor: isRest ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).colorScheme.primary,
            child: Icon(isRest ? Icons.self_improvement : Icons.fitness_center),
          ),
          title: Text('${day.dayName} · ${day.title}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(isRest
              ? 'Recovery day'
              : '${day.exercises.length} exercises · about ${day.estimatedDurationMinutes} min'),
          trailing: isRest ? null : const Icon(Icons.chevron_right),
        ),
        if (!isRest)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _startPlannedWorkout(context, day),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Workout'),
              ),
            ),
          ),
      ]),
    );
  }

  Future<void> _startPlannedWorkout(BuildContext context, PlannedWorkoutDay day) async {
    if (day.isRestDay) return;
    final provider = context.read<WorkoutProvider>();

    if (provider.workoutStarted) {
      final plannedDay = provider.activePlannedWorkoutDay;
      final resume = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('A workout is already active'),
          content: Text(plannedDay == null
              ? 'Your current workout is still running. Continue or finish it before starting this planned workout.'
              : 'Your ${plannedDay.title} workout is still active. Resume it before starting another workout.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Not Now')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Open Active Workout')),
          ],
        ),
      );
      if (resume != true || !context.mounted) return;
      if (plannedDay != null) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => GuidedWorkoutScreen(
            plannedDay: plannedDay,
            planTitle: provider.activeWorkoutPlanTitle ?? 'Workout Plan',
            returnToPlan: false,
          ),
        ));
      } else {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const WorkoutScreen(),
        ));
      }
      return;
    }

    final started = provider.startPlannedWorkout(day, planTitle: plan.title);
    if (!started) return;
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GuidedWorkoutScreen(plannedDay: day, planTitle: plan.title, returnToPlan: false),
    ));
  }
}

class PlannedWorkoutDetailsScreen extends StatelessWidget {
  final PlannedWorkoutDay day;

  const PlannedWorkoutDetailsScreen({super.key, required this.day});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(day.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(Icons.timer_outlined, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text('${day.dayName} · about ${day.estimatedDurationMinutes} minutes', style: const TextStyle(fontWeight: FontWeight.w600))),
              ]),
            ),
          ),
          if (day.muscleGroups.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
              child: Text('Focus: ${day.muscleGroups.join(' · ')}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
          ...day.exercises.asMap().entries.map((entry) {
            final index = entry.key;
            final exercise = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 17, backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Text('${index + 1}', style: TextStyle(color: Theme.of(context).colorScheme.onPrimaryContainer, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(exercise.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Text(exercise.muscleGroup, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ])),
                  ]),
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _detailChip(context, '${exercise.targetSets} sets'),
                    _detailChip(context, '${exercise.targetReps} reps'),
                    _detailChip(context, '${exercise.restSeconds}s rest'),
                  ]),
                  if (exercise.instructions != null) ...[
                    const SizedBox(height: 12),
                    Text(exercise.instructions!, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ],
                ]),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _detailChip(BuildContext context, String label) => Chip(
        label: Text(label),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        visualDensity: VisualDensity.compact,
      );
}
