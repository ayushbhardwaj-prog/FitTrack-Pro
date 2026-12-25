import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout_preferences.dart';
import '../models/workout_plan.dart';
import '../providers/workout_planner_provider.dart';
import '../services/workout_recommendation_engine.dart';
import 'generated_workout_plan_screen.dart';

class WorkoutPlannerScreen extends StatelessWidget {
  const WorkoutPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<WorkoutPlannerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Planner'),
      ),
      body: planner.isLoading
          ? const Center(child: CircularProgressIndicator())
          : _PreferencesForm(preferences: planner.preferences),
    );
  }
}

class _PreferencesForm extends StatelessWidget {
  final WorkoutPreferences preferences;

  const _PreferencesForm({required this.preferences});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth > 700 ? 40.0 : 20.0;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontalPadding, 20, horizontalPadding, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 27,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary, size: 28),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Your training, your way', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 20, fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('Choose what works for you. You can update these anytime.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  _section<FitnessGoal>(
                    context,
                    title: 'Fitness goal',
                    subtitle: 'What would you like to focus on?',
                    icon: Icons.flag_outlined,
                    values: FitnessGoal.values,
                    selected: preferences.fitnessGoal,
                    label: (value) => value.label,
                    onSelected: (value) => _update(context, preferences.copyWith(fitnessGoal: value)),
                  ),
                  _section<ExperienceLevel>(
                    context,
                    title: 'Experience level',
                    subtitle: 'Choose the level that best describes you.',
                    icon: Icons.trending_up,
                    values: ExperienceLevel.values,
                    selected: preferences.experienceLevel,
                    label: (value) => value.label,
                    onSelected: (value) => _update(context, preferences.copyWith(experienceLevel: value)),
                  ),
                  _section<TrainingFrequency>(
                    context,
                    title: 'Training frequency',
                    subtitle: 'How often would you like to train?',
                    icon: Icons.calendar_month_outlined,
                    values: TrainingFrequency.values,
                    selected: preferences.trainingDays,
                    label: (value) => value.label,
                    onSelected: (value) => _update(context, preferences.copyWith(trainingDays: value)),
                  ),
                  _section<AvailableEquipment>(
                    context,
                    title: 'Available equipment',
                    subtitle: 'Select the equipment you can use.',
                    icon: Icons.fitness_center,
                    values: AvailableEquipment.values,
                    selected: preferences.equipment,
                    label: (value) => value.label,
                    onSelected: (value) => _update(context, preferences.copyWith(equipment: value)),
                  ),
                  _section<SessionDuration>(
                    context,
                    title: 'Session duration',
                    subtitle: 'How much time can you set aside?',
                    icon: Icons.timer_outlined,
                    values: SessionDuration.values,
                    selected: preferences.sessionDuration,
                    label: (value) => value.label,
                    onSelected: (value) => _update(context, preferences.copyWith(sessionDuration: value)),
                  ),
                  _section<TrainingStyle>(context, title: 'Training style', subtitle: 'Automatic picks a suitable split for your week.', icon: Icons.view_week_outlined, values: TrainingStyle.values, selected: preferences.trainingStyle, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(trainingStyle: v, clearSelectedTemplate: true))),
                  _section<PrimaryMuscleFocus>(context, title: 'Primary muscle focus', subtitle: 'Balanced keeps volume even across muscle groups.', icon: Icons.center_focus_strong, values: PrimaryMuscleFocus.values, selected: preferences.primaryMuscleFocus, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(primaryMuscleFocus: v))),
                  _section<TrainingIntensity>(context, title: 'Training intensity', subtitle: 'Adjusts sets and effort while keeping sessions manageable.', icon: Icons.bolt_outlined, values: TrainingIntensity.values, selected: preferences.trainingIntensity, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(trainingIntensity: v))),
                  _section<CardioPreference>(context, title: 'Cardio preference', subtitle: 'Controls optional conditioning recommendations.', icon: Icons.directions_run, values: CardioPreference.values, selected: preferences.cardioPreference, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(cardioPreference: v))),
                  _section<WorkoutLocation>(context, title: 'Workout location', subtitle: 'Home plans use exercises marked as home-friendly.', icon: Icons.home_outlined, values: WorkoutLocation.values, selected: preferences.workoutLocation, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(workoutLocation: v))),
                  _section<ExercisePreference>(context, title: 'Exercise preference', subtitle: 'A preference only; available equipment always takes priority.', icon: Icons.fitness_center, values: ExercisePreference.values, selected: preferences.exercisePreference, label: (v) => v.label, onSelected: (v) => _update(context, preferences.copyWith(exercisePreference: v))),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final generationPreferences = preferences.copyWith(
                          clearSelectedTemplate: true,
                          planCreationMode: PlanCreationMode.quickPlan,
                        );
                        final WorkoutPlan plan;
                        try {
                          plan = const WorkoutRecommendationEngine().generate(generationPreferences);
                        } on ArgumentError catch (error) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message.toString())));
                          return;
                        }
                        await context.read<WorkoutPlannerProvider>().updatePreferences(generationPreferences);
                        if (!context.mounted) return;
                        Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => GeneratedWorkoutPlanScreen(
                            plan: plan,
                          ),
                        ));
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate My Plan'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _update(BuildContext context, WorkoutPreferences updated) {
    return context.read<WorkoutPlannerProvider>().updatePreferences(updated);
  }

  Widget _section<T>(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required ValueChanged<T> onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 3),
                Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
              ])),
            ]),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: values.map((value) {
                  final isSelected = value == selected;
                  return SizedBox(
                    width: width,
                    child: InkWell(
                      onTap: () => onSelected(value),
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        constraints: const BoxConstraints(minHeight: 52),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(children: [
                          Icon(
                            isSelected ? Icons.check_circle : Icons.circle_outlined,
                            size: 19,
                            color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(
                            label(value),
                            style: TextStyle(fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal),
                          )),
                        ]),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ]),
        ),
      ),
    );
  }
}
