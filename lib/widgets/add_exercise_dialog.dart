import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/exercise_set.dart';
import 'exercise_picker.dart';

class AddExerciseDialog extends StatefulWidget {
  final String workoutDay;
  final Function(Exercise) onSave;

  const AddExerciseDialog({
    super.key,
    required this.workoutDay,
    required this.onSave,
  });

  @override
  State<AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<AddExerciseDialog> {
  String? selectedExercise;
  final List<TextEditingController> weightControllers = [];
  final List<TextEditingController> repsControllers = [];

  void _addSet() {
    setState(() {
      weightControllers.add(TextEditingController()..addListener(_refresh));
      repsControllers.add(TextEditingController()..addListener(_refresh));
    });
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _removeSet(int index) {
    setState(() {
      weightControllers.removeAt(index).dispose();
      repsControllers.removeAt(index).dispose();
    });
  }

  @override
  void dispose() {
    for (final controller in [...weightControllers, ...repsControllers]) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _volume {
    var volume = 0.0;
    for (var i = 0; i < weightControllers.length; i++) {
      final weight = double.tryParse(weightControllers[i].text.trim());
      final reps = int.tryParse(repsControllers[i].text.trim());
      if (weight != null && weight >= 0 && reps != null && reps > 0) {
        volume += weight * reps;
      }
    }
    return volume;
  }

  void _saveExercise() {
    if (selectedExercise == null) return;
    final sets = <ExerciseSet>[];
    for (var i = 0; i < weightControllers.length; i++) {
      final weight = double.tryParse(weightControllers[i].text.trim());
      final reps = int.tryParse(repsControllers[i].text.trim());
      if (weight == null || !weight.isFinite || weight < 0 || reps == null || reps <= 0) {
        continue;
      }
      sets.add(ExerciseSet(weight: weight, reps: reps));
    }
    if (sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one valid set to save.')),
      );
      return;
    }
    widget.onSave(Exercise(
      workoutDay: widget.workoutDay,
      name: selectedExercise!,
      sets: sets,
    ));
    Navigator.pop(context);
  }

  Future<void> _chooseExercise() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExercisePicker(
        workoutDay: widget.workoutDay,
        onSelected: (exercise) => setState(() => selectedExercise = exercise.name),
      ),
    );
  }

  Widget _setCard(int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(children: [
            Text('Set ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            if (weightControllers.length > 1)
              IconButton(
                tooltip: 'Remove set',
                onPressed: () => _removeSet(index),
                icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              ),
          ]),
          TextField(
            controller: weightControllers[index],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Weight (kg)', prefixIcon: Icon(Icons.fitness_center)),
          ),
          TextField(
            controller: repsControllers[index],
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Reps', prefixIcon: Icon(Icons.repeat)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 45, height: 5, decoration: BoxDecoration(color: colors.outline, borderRadius: BorderRadius.circular(20)))),
              const SizedBox(height: 20),
              const Text('Add Exercise', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              Text(widget.workoutDay, style: TextStyle(color: colors.onSurfaceVariant, fontSize: 16)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _chooseExercise,
                  icon: const Icon(Icons.search),
                  label: Text(selectedExercise ?? 'Choose Exercise'),
                ),
              ),
              if (selectedExercise != null) ...[
                const SizedBox(height: 18),
                Text(selectedExercise!, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: colors.primary)),
                const SizedBox(height: 14),
                ...List.generate(weightControllers.length, _setCard),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(onPressed: _addSet, icon: const Icon(Icons.add), label: const Text('Add Set')),
                ),
                const SizedBox(height: 14),
                Card(color: colors.primaryContainer, child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Valid sets: ${_validSetCount}'),
                    Text('Volume: ${_volume.toStringAsFixed(0)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                )),
              ],
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(
                  onPressed: selectedExercise == null || _validSetCount == 0 ? null : _saveExercise,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Exercise'),
                )),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  int get _validSetCount {
    var count = 0;
    for (var i = 0; i < weightControllers.length; i++) {
      final weight = double.tryParse(weightControllers[i].text.trim());
      final reps = int.tryParse(repsControllers[i].text.trim());
      if (weight != null && weight.isFinite && weight >= 0 && reps != null && reps > 0) count++;
    }
    return count;
  }
}
