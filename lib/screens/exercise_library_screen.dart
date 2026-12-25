import 'package:flutter/material.dart';

import '../data/exercise_data.dart';
import '../data/exercise_guides.dart';
import '../data/exercise_media.dart';
import 'exercise_guide_screen.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedMuscleGroup = 'All muscles';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muscleGroups =
        exerciseDatabase
            .map((exercise) => exercise.muscleGroup)
            .toSet()
            .toList()
          ..sort();
    final query = _searchController.text.trim().toLowerCase();
    final exercises = exerciseDatabase.where((exercise) {
      final matchesGroup =
          _selectedMuscleGroup == 'All muscles' ||
          exercise.muscleGroup == _selectedMuscleGroup;
      final matchesName = exercise.name.toLowerCase().contains(query);
      return matchesGroup && matchesName;
    }).toList()..sort((first, second) => first.name.compareTo(second.name));

    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Library')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search exercises',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                for (final group in ['All muscles', ...muscleGroups])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(group),
                      selected: _selectedMuscleGroup == group,
                      onSelected: (_) =>
                          setState(() => _selectedMuscleGroup = group),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: Row(
              children: [
                Text(
                  '${exercises.length} ${exercises.length == 1 ? 'exercise' : 'exercises'}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: exercises.isEmpty
                ? Center(
                    child: Text(
                      'No exercises match your search.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      final guide = exerciseGuideById(exercise.stableId);
                      final media =
                          openExerciseMediaByFitTrackId[exercise.stableId];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ExerciseGuideScreen(
                                exerciseId: exercise.stableId,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                _ExerciseThumbnail(assetPath: media?.assetPath),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        guide?.exerciseName ?? exercise.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${exercise.muscleGroup} · ${_equipmentName(exercise.equipment)}${guide == null ? '' : ' · ${_capitalize(guide.difficulty.name)}'}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right,
                                  color: colors.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseThumbnail extends StatelessWidget {
  final String? assetPath;

  const _ExerciseThumbnail({this.assetPath});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 74,
        height: 74,
        child: assetPath == null
            ? ColoredBox(
                color: colors.primaryContainer,
                child: Icon(Icons.fitness_center, color: colors.primary),
              )
            : Image.asset(
                assetPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: colors.primaryContainer,
                  child: Icon(Icons.fitness_center, color: colors.primary),
                ),
              ),
      ),
    );
  }
}

String _equipmentName(ExerciseEquipment equipment) => switch (equipment) {
  ExerciseEquipment.unknown => 'Equipment varies',
  ExerciseEquipment.barbell => 'Barbell',
  ExerciseEquipment.dumbbell => 'Dumbbells',
  ExerciseEquipment.machine => 'Machine',
  ExerciseEquipment.cable => 'Cable',
  ExerciseEquipment.bodyweight => 'Bodyweight',
  ExerciseEquipment.kettlebell => 'Kettlebell',
  ExerciseEquipment.resistanceBand => 'Resistance band',
};

String _capitalize(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
