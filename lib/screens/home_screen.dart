import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/daily_workout_stats.dart';
import '../providers/workout_provider.dart';
import '../widgets/progress_dashboard.dart';
import 'workout_planner_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onWorkoutPressed;

  const HomeScreen({
    super.key,
    required this.onWorkoutPressed,
  });

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return "Good Morning";
    if (hour >= 12 && hour < 17) return "Good Afternoon";
    if (hour >= 17 && hour < 21) return "Good Evening";
    return "Good Night";
  }

  String getMotivation() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return "Start your day strong! 💪";
    if (hour >= 12 && hour < 17) return "Keep the momentum going! 🔥";
    if (hour >= 17 && hour < 21) return "Finish the day with a great workout! 🏋️";
    return "Recovery is part of the journey. 🌙";
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();

    final dailyStats = provider.todayStats;
    final todaysWorkouts = provider.workoutHistory
        .where((session) => DailyWorkoutStats.isDateToday(session.date))
        .toList();
    final lastWorkout = todaysWorkouts.isNotEmpty ? todaysWorkouts.first : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("FitTrack Pro"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "${getGreeting()} 👋",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              "Welcome back, Ayush",
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              getMotivation(),
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Today's Progress",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ProgressDashboard(
              calories: dailyStats.caloriesBurned,
              sets: dailyStats.setsCompleted,
              exercises: dailyStats.exercisesCompleted,
              durationSeconds: dailyStats.workoutDurationSeconds,
            ),

            const SizedBox(height: 22),

            Card(
              clipBehavior: Clip.antiAlias,
              child: Container(
                color: Theme.of(context).colorScheme.surface,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Workout Planner',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    Text(
                      'Build a training plan around your goals.',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const WorkoutPlannerScreen(),
                        )),
                        icon: const Icon(Icons.tune),
                        label: const Text('Open Planner'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Today's Activity",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [

                    ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.blue,
                        child: Icon(
                          Icons.fitness_center,
                          color: Colors.white,
                        ),
                      ),
                      title: const Text("Workouts Today"),
                      subtitle: const Text("Completed and active sessions"),
                      trailing: Text(
                        dailyStats.workoutsToday.toString(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const Divider(),

                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(.10),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Row(
                        children: [

                          Icon(
                            Icons.trending_up,
                            color: Colors.blue,
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              "Keep training consistently! 💪",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            Card(
  elevation: 5,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  ),
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: lastWorkout == null
        ? const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "No workout sessions completed today.",
                style: TextStyle(fontSize: 18),
              ),
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Latest Workout Today",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [

                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.blue,
                    child: Icon(
                      Icons.fitness_center,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        Text(
                          lastWorkout.day,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(.15),
                            borderRadius:
                                BorderRadius.circular(30),
                          ),
                          child: const Text(
                            "Latest Workout",
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [

                  _buildChip(
                    context,
                    Icons.sports_gymnastics,
                    lastWorkout.endedEarly
                        ? "${lastWorkout.completedExercises}/${lastWorkout.expectedExerciseCount}"
                        : "${lastWorkout.totalExercises}",
                    "Exercises",
                    Colors.blue,
                  ),

                  _buildChip(
                    context,
                    Icons.layers,
                    lastWorkout.endedEarly
                        ? "${lastWorkout.totalSets}/${lastWorkout.expectedSetCount}"
                        : "${lastWorkout.totalSets}",
                    "Sets",
                    Colors.blue,
                  ),

                  _buildChip(
                    context,
                    Icons.local_fire_department,
                    "${lastWorkout.caloriesBurned} kcal",
                    "Calories",
                    Colors.blue,
                  ),

                  _buildChip(
                    context,
                    Icons.timer,
                    "${lastWorkout.durationMinutes} min",
                    "Duration",
                    Colors.deepPurple,
                  ),
                ],
              ),
            ],
          ),
  ),
),

const SizedBox(height: 30),

SizedBox(
  width: double.infinity,
  height: 60,
  child: ElevatedButton.icon(
    icon: Icon(
      provider.workoutStarted
          ? Icons.play_circle_fill_rounded
          : Icons.play_arrow,
    ),
    label: Text(
      provider.workoutStarted
          ? "Continue Workout"
          : "Start Workout",
      style: const TextStyle(
        fontSize: 20,
      ),
    ),
    style: ElevatedButton.styleFrom(
    ),
    onPressed: onWorkoutPressed,
  ),
),
          ],
        ),
      ),
    );
  }
  Widget _buildChip(
  BuildContext context,
  IconData icon,
  String value,
  String label,
  Color color,
) {
  return Container(
    width: 155,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withOpacity(.12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [

        Icon(
          icon,
          color: color,
          size: 28,
        ),

        const SizedBox(height: 8),

        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
      ],
    ),
  );
}
}
