import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/workout_templates.dart';
import '../models/existing_plan_configuration.dart';
import '../models/workout_preferences.dart';
import '../providers/workout_planner_provider.dart';
import '../services/workout_recommendation_engine.dart';
import 'generated_workout_plan_screen.dart';

class ExistingPlanScreen extends StatelessWidget {
  const ExistingPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutPlannerProvider>();
    final configuration = provider.existingPlanConfiguration;
    WorkoutTemplate? selectedTemplate;
    for (final template in workoutTemplates) {
      if (template.id == configuration.selectedTemplateId) {
        selectedTemplate = template;
        break;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Existing Plan')),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(builder: (context, constraints) {
              final inset = constraints.maxWidth > 800 ? 36.0 : 16.0;
              return ListView(
                padding: EdgeInsets.fromLTRB(inset, 12, inset, 28),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Choose Your Workout Template', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text('Browse all 20 plans. Your Quick Plan preferences do not limit this catalogue.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 14),
                        for (final category in WorkoutTemplateCategory.values)
                          _category(context, category, configuration.selectedTemplateId),
                        if (selectedTemplate != null) ...[
                          const SizedBox(height: 14),
                          _configurationCard(context, selectedTemplate, configuration),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _generate(context, selectedTemplate!, configuration),
                              icon: const Icon(Icons.auto_awesome),
                              label: Text('Generate ${selectedTemplate.name}'),
                              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                            ),
                          ),
                        ] else
                          Card(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            child: const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Select a template above to configure and generate its plan.'),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ],
              );
            }),
    );
  }

  Widget _category(BuildContext context, WorkoutTemplateCategory category, String? selectedId) {
    final templates = workoutTemplates.where((template) => template.category == category);
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ExpansionTile(
        key: PageStorageKey<WorkoutTemplateCategory>(category),
        title: Text(getWorkoutTemplateCategoryLabel(category), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${templates.length} templates'),
        children: [for (final template in templates) _templateCard(context, template, template.id == selectedId)],
      ),
    );
  }

  Widget _templateCard(BuildContext context, WorkoutTemplate template, bool selected) {
    final colors = Theme.of(context).colorScheme;
    final requirements = template.equipment?.label ?? 'Uses the equipment you configure';
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: InkWell(
        onTap: () {
          final provider = context.read<WorkoutPlannerProvider>();
          final current = provider.existingPlanConfiguration;
          final configuration = current.selectedTemplateId == template.id
              ? current
              : ExistingPlanConfiguration.forTemplate(template);
          provider.updateExistingPlanConfiguration(configuration);
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? colors.primaryContainer : colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? colors.primary : Theme.of(context).dividerColor, width: selected ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(template.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked, color: selected ? colors.primary : colors.onSurfaceVariant),
            ]),
            const SizedBox(height: 5),
            Text(template.description, style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text('${template.days} days · ${template.split}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            Text('Experience: ${template.levels.map((level) => level.label).join(', ')}', style: const TextStyle(fontSize: 12)),
            Text('Goals: ${template.goals.map((goal) => goal.label).join(', ')}', style: const TextStyle(fontSize: 12)),
            Text('Equipment: $requirements', style: const TextStyle(fontSize: 12)),
          ]),
        ),
      ),
    );
  }

  Widget _configurationCard(BuildContext context, WorkoutTemplate template, ExistingPlanConfiguration value) {
    final provider = context.read<WorkoutPlannerProvider>();
    final colors = Theme.of(context).colorScheme;
    void update(ExistingPlanConfiguration configuration) {
      provider.updateExistingPlanConfiguration(configuration);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Configure ${template.name}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('The ${template.days}-day schedule is part of this template and stays fixed.', style: TextStyle(color: colors.onSurfaceVariant)),
          const SizedBox(height: 14),
          _choice<ExperienceLevel>('Experience level', value.experienceLevel, template.levels, (v) => v.label, (v) => update(value.copyWith(experienceLevel: v))),
          _choice<AvailableEquipment>('Available equipment', value.equipment, _equipmentOptions(template), (v) => v.label, (v) => update(value.copyWith(equipment: v))),
          _choice<SessionDuration>('Workout duration', value.sessionDuration, SessionDuration.values, (v) => v.label, (v) => update(value.copyWith(sessionDuration: v))),
          _choice<TrainingIntensity>('Training intensity', value.trainingIntensity, TrainingIntensity.values, (v) => v.label, (v) => update(value.copyWith(trainingIntensity: v))),
          _choice<CardioPreference>('Cardio preference', value.cardioPreference, CardioPreference.values, (v) => v.label, (v) => update(value.copyWith(cardioPreference: v))),
          _choice<PrimaryMuscleFocus>('Primary muscle focus', value.primaryMuscleFocus, PrimaryMuscleFocus.values, (v) => v.label, (v) => update(value.copyWith(primaryMuscleFocus: v))),
          _choice<ExercisePreference>('Exercise preference', value.exercisePreference, ExercisePreference.values, (v) => v.label, (v) => update(value.copyWith(exercisePreference: v))),
          _choice<WorkoutLocation>('Workout location', value.workoutLocation, WorkoutLocation.values, (v) => v.label, (v) => update(value.copyWith(workoutLocation: v))),
          if (template.equipment != null)
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text('This template keeps its ${template.equipment!.label.toLowerCase()} exercise restriction, even when broader equipment is available.', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
            ),
        ]),
      ),
    );
  }

  List<AvailableEquipment> _equipmentOptions(WorkoutTemplate template) {
    if (template.equipment == null) return AvailableEquipment.values;
    return [template.equipment!, AvailableEquipment.fullGym].toSet().toList();
  }

  Widget _choice<T>(String label, T value, List<T> options, String Function(T) title, ValueChanged<T> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: DropdownButtonFormField<T>(
          value: options.contains(value) ? value : options.first,
          isExpanded: true,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          items: options.map((option) => DropdownMenuItem<T>(value: option, child: Text(title(option)))).toList(),
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      );

  Future<void> _generate(BuildContext context, WorkoutTemplate template, ExistingPlanConfiguration configuration) async {
    try {
      final plan = const WorkoutRecommendationEngine().generateForTemplate(template.id, configuration);
      if (!context.mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => GeneratedWorkoutPlanScreen(plan: plan),
      ));
    } on ArgumentError catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
  }
}
