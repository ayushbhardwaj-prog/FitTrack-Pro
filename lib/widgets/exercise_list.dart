import 'package:flutter/material.dart';

import '../models/exercise_set.dart';
import '../providers/workout_provider.dart';
import 'set_editor_dialog.dart';

class ExerciseList extends StatefulWidget {
  final WorkoutProvider provider;
  final bool readOnly;

  const ExerciseList({super.key, required this.provider, this.readOnly = false});

  @override
  State<ExerciseList> createState() => _ExerciseListState();
}

class _ExerciseListState extends State<ExerciseList> {
  final Set<int> expandedCards = {};

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final exercises = widget.provider.currentWorkout?.exercises ?? [];
    if (exercises.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.fitness_center, size: 72, color: colors.onSurfaceVariant),
          SizedBox(height: 16),
          Text('No Exercises Yet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Tap the + button to add your first exercise.', textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant)),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        final expanded = expandedCards.contains(index);
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            ListTile(
              onTap: () => setState(() => expanded ? expandedCards.remove(index) : expandedCards.add(index)),
              leading: CircleAvatar(backgroundColor: colors.primaryContainer, foregroundColor: colors.primary, child: const Icon(Icons.fitness_center)),
              title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text(expanded ? 'Tap a set to edit it' : 'Tap to view sets'),
              trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Divider(),
                  if (exercise.sets.isEmpty)
                    const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('No sets recorded yet.'))
                  else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(color: colors.primaryContainer, borderRadius: BorderRadius.circular(10)),
                      child: const Row(children: [
                        Expanded(child: Text('SET', style: TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(child: Text('WEIGHT', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                        Expanded(child: Text('REPS', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    ...exercise.sets.asMap().entries.map((entry) => InkWell(
                      onTap: widget.readOnly ? null : () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => SetEditorDialog(
                          initialSet: entry.value,
                          onSave: (updated) => widget.provider.updateSet(index, entry.key, updated),
                          onDelete: () => widget.provider.deleteSet(index, entry.key),
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 7),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                        child: Row(children: [
                          Expanded(child: Text('Set ${entry.key + 1}')),
                          Expanded(child: Text('${entry.value.weight} kg', textAlign: TextAlign.center)),
                          Expanded(child: Text('${entry.value.reps}', textAlign: TextAlign.center)),
                        ]),
                      ),
                    )),
                  ],
                  Card(
                    color: colors.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(children: [
                        Text('Total sets: ${exercise.totalSets}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Volume: ${exercise.totalVolume.toStringAsFixed(0)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!widget.readOnly) SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.add),
                      label: const Text('Add Set'),
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => SetEditorDialog(
                          onSave: (ExerciseSet set) => widget.provider.addSetToExercise(index, set),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!widget.readOnly) SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        widget.provider.deleteExercise(index);
                        setState(() => expandedCards.remove(index));
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete Exercise'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.error,
                        side: BorderSide(color: colors.error),
                      ),
                    ),
                  ),
                ]),
              ),
              crossFadeState: expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 250),
            ),
          ]),
        );
      },
    );
  }
}
