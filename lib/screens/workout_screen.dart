import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/exercise.dart';
import '../providers/workout_provider.dart';
import '../widgets/add_exercise_dialog.dart';
import '../widgets/current_workout_card.dart';
import '../widgets/exercise_list.dart';
import '../widgets/workout_day_sheet.dart';
import 'guided_workout_screen.dart';
import 'workout_planner_screen.dart';
import 'existing_plan_screen.dart';
import '../models/workout_preferences.dart';
import '../providers/workout_planner_provider.dart';
import 'exercise_hub_screen.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  Future<void> openPlanner(PlanCreationMode mode) async {
    final planner = context.read<WorkoutPlannerProvider>();
    if (planner.isLoading) await planner.loadPreferences();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => mode == PlanCreationMode.quickPlan
            ? const WorkoutPlannerScreen()
            : const ExistingPlanScreen(),
      ),
    );
  }

  Future<void> startWorkout(String day) async {
    final provider = context.read<WorkoutProvider>();

    final intensity = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text("Select Workout Intensity"),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, "Light"),
              child: const ListTile(
                leading: Icon(
                  Icons.circle,
                  color: Color.fromARGB(255, 35, 52, 66),
                ),
                title: Text("Light"),
                subtitle: Text("≈ 4 kcal/min"),
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, "Moderate"),
              child: const ListTile(
                leading: Icon(Icons.circle, color: Colors.orange),
                title: Text("Moderate"),
                subtitle: Text("≈ 6 kcal/min"),
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, "Heavy"),
              child: const ListTile(
                leading: Icon(Icons.circle, color: Colors.red),
                title: Text("Heavy"),
                subtitle: Text("≈ 8 kcal/min"),
              ),
            ),
          ],
        );
      },
    );

    if (intensity == null) return;

    provider.setWorkoutIntensity(intensity);
    if (!provider.startWorkout(day) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Finish the active workout before starting another.'),
        ),
      );
    }
  }

  void resumePlannedWorkout() {
    final plannedDay = context.read<WorkoutProvider>().activePlannedWorkoutDay;
    final provider = context.read<WorkoutProvider>();
    if (plannedDay == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuidedWorkoutScreen(
          plannedDay: plannedDay,
          planTitle: provider.activeWorkoutPlanTitle ?? 'Workout Plan',
          returnToPlan: false,
        ),
      ),
    );
  }

  Future<void> finishWorkout() async {
    await context.read<WorkoutProvider>().finishWorkout();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Workout saved successfully! 💪"),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  void addExercise() {
    final provider = context.read<WorkoutProvider>();

    if (provider.currentWorkout == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(255, 43, 67, 87),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddExerciseDialog(
        workoutDay: provider.currentWorkout!.day,
        onSave: (Exercise exercise) {
          provider.addExercise(exercise);
        },
      ),
    );
  }

  void deleteExercise(int index) {
    context.read<WorkoutProvider>().deleteExercise(index);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final plannedWorkoutInProgress = provider.isPlannedWorkoutInProgress;
    final workoutActive = provider.currentWorkout != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Workout')),
      floatingActionButton: workoutActive
          ? FloatingActionButton.extended(
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: Icon(
                plannedWorkoutInProgress
                    ? Icons.play_circle_outline
                    : Icons.add,
              ),
              label: Text(
                plannedWorkoutInProgress
                    ? 'Resume Planned Workout'
                    : 'Add Exercise',
              ),
              onPressed: plannedWorkoutInProgress
                  ? resumePlannedWorkout
                  : addExercise,
            )
          : null,
      body: workoutActive
          ? Column(
              children: [
                CurrentWorkoutCard(
                  workout: provider.currentWorkout!,
                  onFinish: finishWorkout,
                  showFinishButton: !plannedWorkoutInProgress,
                ),
                Expanded(
                  child: ExerciseList(
                    provider: provider,
                    readOnly: plannedWorkoutInProgress,
                  ),
                ),
              ],
            )
          : _TrainingChoices(
              onGeneratePlan: () => openPlanner(PlanCreationMode.quickPlan),
              onChoosePlan: () =>
                  openPlanner(PlanCreationMode.chooseExistingPlan),
              onStartWorkout: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => WorkoutDaySheet(onSelected: startWorkout),
              ),
              onExerciseDemo: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExerciseHubScreen(),
                ),
              ),
            ),
    );
  }
}

class _TrainingChoices extends StatelessWidget {
  final VoidCallback onGeneratePlan;
  final VoidCallback onChoosePlan;
  final VoidCallback onStartWorkout;
  final VoidCallback onExerciseDemo;

  const _TrainingChoices({
    required this.onGeneratePlan,
    required this.onChoosePlan,
    required this.onStartWorkout,
    required this.onExerciseDemo,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth > 760;
        final cards = [
          _TrainingOptionCard(
            icon: Icons.auto_awesome,
            title: 'Generate a Workout Plan',
            description:
                'Build a personalised weekly training plan based on your fitness goals and preferences.',
            action: onGeneratePlan,
          ),
          _TrainingOptionCard(
            icon: Icons.view_list_rounded,
            title: 'Choose an Existing Plan',
            description:
                'Explore our collection of 21 workout templates and choose your preferred training programme.',
            action: onChoosePlan,
          ),
          _TrainingOptionCard(
            icon: Icons.play_arrow_rounded,
            title: 'Start a Random Workout',
            description:
                'Start training immediately without following a predefined weekly plan. Build your session yourself.',
            action: onStartWorkout,
          ),
          _TrainingOptionCard(
            icon: Icons.ondemand_video_rounded,
            title: 'Exercise Demo',
            description:
                'Explore exercise guides, animated demonstrations and the 3D Studio preview.',
            action: onExerciseDemo,
          ),
        ];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    "Let's Get Moving",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose how you want to train today.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (horizontal)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var index = 0; index < cards.length; index++) ...[
                          if (index > 0) const SizedBox(width: 14),
                          Expanded(child: cards[index]),
                        ],
                      ],
                    )
                  else
                    Column(
                      children: [
                        for (final card in cards)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: card,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TrainingOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback action;

  const _TrainingOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action,
        child: Container(
          constraints: const BoxConstraints(minHeight: 172),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: colors.primary.withValues(alpha: .22)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.primary,
                radius: 25,
                child: Icon(icon, size: 27),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 7),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(Icons.arrow_forward, size: 18, color: colors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
