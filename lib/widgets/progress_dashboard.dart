import 'package:flutter/material.dart';

class ProgressDashboard extends StatelessWidget {
  final int calories;
  final int sets;
  final int exercises;
  final int durationSeconds;

  const ProgressDashboard({
    super.key,
    required this.calories,
    required this.sets,
    required this.exercises,
    required this.durationSeconds,
  });

  Widget buildRow(
    BuildContext context,
    IconData icon,
    Color color,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [

          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(.15),
            child: Icon(
              icon,
              color: color,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final duration = Duration(seconds: durationSeconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final durationLabel = hours > 0
        ? '${hours}h ${minutes}m'
        : duration.inMinutes > 0
            ? '${duration.inMinutes} min'
            : duration.inSeconds > 0
                ? '${duration.inSeconds}s'
                : '0 min';

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            buildRow(
              context,
              Icons.local_fire_department_outlined,
              primary,
              "Calories Burned",
              "$calories kcal",
            ),

            const Divider(),

            buildRow(
              context,
              Icons.layers,
              primary,
              "Sets Completed",
              sets.toString(),
            ),

            const Divider(),

            buildRow(
              context,
              Icons.accessibility_new,
              primary,
              "Exercises Completed",
              exercises.toString(),
            ),

            const Divider(),

            buildRow(
              context,
              Icons.timer_outlined,
              primary,
              "Workout Duration",
              durationLabel,
            ),
          ],
        ),
      ),
    );
  }
}
